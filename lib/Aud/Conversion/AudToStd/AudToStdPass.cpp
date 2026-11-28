#include "Patterns.h"

#include "Aud/Conversion/AudPasses.h"
#include "Aud/IR/AudDialect.h"
#include "Aud/IR/AudTypes.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/Func/Transforms/FuncConversions.h"
#include "mlir/Dialect/Math/IR/Math.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Transforms/DialectConversion.h"

using namespace mlir;
using namespace mlir::aud;

namespace {

struct ConvertAudToStdPass
    : PassWrapper<ConvertAudToStdPass, OperationPass<ModuleOp>> {
  MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(ConvertAudToStdPass)

  ConvertAudToStdPass() = default;
  ConvertAudToStdPass(const ConvertAudToStdPass &other) : PassWrapper(other) {}

  Option<int64_t> blockSize{*this, "block-size",
                            llvm::cl::desc("Samples per block"),
                            llvm::cl::init(128)};
  Option<double> sampleRate{*this, "sample-rate",
                            llvm::cl::desc("Sample rate in Hz"),
                            llvm::cl::init(48000.0)};

  StringRef getArgument() const final { return "convert-aud-to-std"; }
  StringRef getDescription() const final {
    return "Lower the aud dialect to scf/arith/math/memref";
  }

  void getDependentDialects(DialectRegistry &registry) const override {
    registry.insert<arith::ArithDialect, func::FuncDialect, math::MathDialect,
                    memref::MemRefDialect, scf::SCFDialect>();
  }

  void runOnOperation() override {
    MLIRContext *ctx = &getContext();
    int64_t n = blockSize;
    double sr = sampleRate;

    TypeConverter tc;
    tc.addConversion([](Type t) { return t; });
    tc.addConversion([n](SigType t) -> Type {
      return MemRefType::get({n}, t.getElementType());
    });
    // ATENÇÃO: o MLIR tenta os conversores do último para o primeiro, então
    // este (dinâmico) é o que vence. Remova um dos dois conforme a intenção.
    tc.addConversion([](SigType t) -> Type {
      return MemRefType::get({ShapedType::kDynamic}, t.getElementType());
    });

    ConversionTarget target(*ctx);
    target.addLegalDialect<arith::ArithDialect, math::MathDialect,
                           memref::MemRefDialect, scf::SCFDialect>();
    target.addLegalOp<ModuleOp>();
    target.addDynamicallyLegalOp<UnrealizedConversionCastOp>(
        [&](UnrealizedConversionCastOp op) {
          return tc.isLegal(op.getOperandTypes());
        });
    target.addIllegalDialect<AudDialect>();
    target.addDynamicallyLegalOp<func::FuncOp>([&](func::FuncOp op) {
      return tc.isSignatureLegal(op.getFunctionType()) &&
             tc.isLegal(&op.getBody());
    });
    target.addDynamicallyLegalOp<func::ReturnOp>(
        [&](func::ReturnOp op) { return tc.isLegal(op.getOperandTypes()); });
    target.addDynamicallyLegalOp<func::CallOp>([&](func::CallOp op) {
      return tc.isLegal(op.getOperandTypes()) &&
             tc.isLegal(op.getResultTypes());
    });

    RewritePatternSet patterns(ctx);
    populateAudArithmeticPatterns(tc, patterns);
    populateAudCastPatterns(tc, patterns);
    populateAudOscillatorPatterns(tc, patterns, sr);
    populateAudCombinatorPatterns(tc, patterns, sr);
    populateFunctionOpInterfaceTypeConversionPattern<func::FuncOp>(patterns, tc);
    populateReturnOpTypeConversionPattern(patterns, tc);
    populateCallOpTypeConversionPattern(patterns, tc);

    if (failed(applyPartialConversion(getOperation(), target, std::move(patterns))))
      signalPassFailure();
  }
};

} // namespace

void mlir::aud::registerAudPasses() { PassRegistration<ConvertAudToStdPass>(); }