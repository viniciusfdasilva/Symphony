#include "../Patterns.h"
#include "../Utils/PatternUtils.h"

#include "Aud/IR/AudDialect.h"
#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudTypes.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Transforms/DialectConversion.h"

using namespace mlir;
using namespace mlir::aud;

namespace {

// gain[i] = min(1, i / A, (N - 1 - i) / R), com A e R em amostras.
// A rampa de ataque (ou de liberação) só é gerada se A (ou R) for > 0.
struct EnvLowering : OpConversionPattern<EnvOp> {
  EnvLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<EnvOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(EnvOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value in  = adaptor.getInput();
    Value out = allocSignal(rw, loc, ty, in);
    Value n   = signalLength(rw, loc, ty, in);

    double attackSamples  = op.getAttackAttr().getValueAsDouble()  * sampleRate;
    double releaseSamples = op.getReleaseAttr().getValueAsDouble() * sampleRate;

    auto cst = [&](double v) -> Value {
      return arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(v));
    };

    Value one      = cst(1.0);
    Value attackC  = attackSamples  > 0.0 ? cst(attackSamples)  : Value();
    Value releaseC = releaseSamples > 0.0 ? cst(releaseSamples) : Value();

    // Índice do último sample em f32 (invariante do loop).
    Value lastF;
    if (releaseC) {
      Value nI = arith::IndexCastOp::create(rw, loc, rw.getI64Type(), n);
      Value nF = arith::SIToFPOp::create(rw, loc, rw.getF32Type(), nI);
      lastF = arith::SubFOp::create(rw, loc, nF, one);
    }

    buildLoop(rw, loc, n, [&](OpBuilder &b, Location l, Value i) {
      Value x  = memref::LoadOp::create(b, l, in, ValueRange{i});
      Value iI = arith::IndexCastOp::create(b, l, b.getI64Type(), i);
      Value iF = arith::SIToFPOp::create(b, l, b.getF32Type(), iI);

      Value gain = one;
      if (attackC) {
        Value up = arith::DivFOp::create(b, l, iF, attackC);
        gain = arith::MinNumFOp::create(b, l, gain, up);
      }
      if (releaseC) {
        Value left = arith::SubFOp::create(b, l, lastF, iF);
        Value down = arith::DivFOp::create(b, l, left, releaseC);
        gain = arith::MinNumFOp::create(b, l, gain, down);
      }

      Value y = arith::MulFOp::create(b, l, x, gain);
      memref::StoreOp::create(b, l, y, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }

private:
  double sampleRate;
};

} // namespace

void mlir::aud::populateAudEnvelopePatterns(const TypeConverter &tc,
                                            RewritePatternSet &patterns,
                                            double sampleRate) {
  patterns.add<EnvLowering>(tc, patterns.getContext(), sampleRate);
}