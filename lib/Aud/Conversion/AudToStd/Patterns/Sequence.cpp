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

struct SilenceLowering : OpConversionPattern<SilenceOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult
  matchAndRewrite(SilenceOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));

    // OscOp/SilenceOp::verify garantem tipo estático.
    Value out  = allocSignal(rw, loc, ty);
    Value zero = arith::ConstantOp::create(
        rw, loc, rw.getFloatAttr(ty.getElementType(), 0.0));

    buildLoop(rw, loc, signalLength(rw, loc, ty),
              [&](OpBuilder &b, Location l, Value i) {
      memref::StoreOp::create(b, l, zero, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }
};

// out[offset_k + i] = in_k[i], com offset_k = soma dos comprimentos anteriores.
struct ConcatLowering : OpConversionPattern<ConcatOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult
  matchAndRewrite(ConcatOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    ValueRange ins = adaptor.getInputs();

    // Comprimento de cada entrada: constante, ou memref.dim se dinâmica.
    SmallVector<Value> lens;
    for (Value v : ins)
      lens.push_back(signalLength(rw, loc, cast<MemRefType>(v.getType()), v));

    Value out;
    if (!ty.isDynamicDim(0)) {
      out = memref::AllocOp::create(rw, loc, ty);
    } else {
      Value total = lens[0];
      for (size_t k = 1; k < lens.size(); ++k)
        total = arith::AddIOp::create(rw, loc, total, lens[k]);
      out = memref::AllocOp::create(rw, loc, ty, ValueRange{total});
    }

    Value offset = arith::ConstantIndexOp::create(rw, loc, 0);
    for (size_t k = 0; k < ins.size(); ++k) {
      Value in = ins[k];
      Value n = lens[k];
      Value base = offset;

      buildLoop(rw, loc, n, [&](OpBuilder &b, Location l, Value i) {
        Value x   = memref::LoadOp::create(b, l, in, ValueRange{i});
        Value idx = arith::AddIOp::create(b, l, base, i);
        memref::StoreOp::create(b, l, x, out, ValueRange{idx});
      });

      offset = arith::AddIOp::create(rw, loc, offset, n);
    }

    rw.replaceOp(op, out);
    return success();
  }
};

} // namespace

void mlir::aud::populateAudSequencePatterns(const TypeConverter &tc,
                                            RewritePatternSet &patterns) {
  patterns.add<SilenceLowering, ConcatLowering>(tc, patterns.getContext());
}