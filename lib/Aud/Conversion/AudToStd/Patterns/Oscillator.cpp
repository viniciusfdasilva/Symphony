#include "../Patterns.h"
#include "../Utils/LoopBuilder.h"
#include "../Utils/WaveGen.h"

#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudTypes.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include <cmath>

using namespace mlir;
using namespace mlir::aud;

namespace {

struct OscLowering : OpConversionPattern<OscOp> {
  OscLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<OscOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(OscOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));

    double freq = op.getFreqAttr().getValueAsDouble();
    WaveShape shape = op.getShape();
    int64_t samples = op.getSamplesAttr().getInt();

    Value out;
    if (ty.isDynamicDim(0)) {
      Value n = arith::ConstantIndexOp::create(rw, loc, samples);
      out = memref::AllocOp::create(rw, loc, ty, ValueRange{n});
    } else {
      if (ty.getDimSize(0) != samples)
        return rw.notifyMatchFailure(op, "result size doesn't match samples");
      out = memref::AllocOp::create(rw, loc, ty);
    }

    double k = freq / sampleRate; // ciclos/amostra, sem 2π
    Value kV = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(k));

    buildLoop(rw, loc, samples, [&](OpBuilder &b, Location l, Value i) {
      Value s = generateWave(shape, kV, b, l, i);
      memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }

private:
  double sampleRate;
};

struct TransposeLowering : OpConversionPattern<TransposeOp> {
  TransposeLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<TransposeOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(TransposeOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    auto osc = op.getFreq().getDefiningOp<OscOp>();
    if (!osc)
      return rw.notifyMatchFailure(op, "input must come directly from aud.osc");

    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));

    int32_t semitone = op.getSemitone();
    double newHz = osc.getFreq().convertToDouble() * std::pow(2.0, semitone / 12.0);
    double k = newHz / sampleRate; // ciclos/amostra, sem 2π (corrigido)

    Value out = allocAndFillWave(rw, op.getLoc(), ty, osc.getShape(), k,
                                 ty.getDimSize(0));
    rw.replaceOp(op, out);
    return success();
  }

private:
  double sampleRate;
};

} // namespace

void mlir::aud::populateAudOscillatorPatterns(const TypeConverter &tc,
                                              RewritePatternSet &patterns,
                                              double sampleRate) {
  patterns.add<OscLowering, TransposeLowering>(tc, patterns.getContext(),
                                               sampleRate);
}