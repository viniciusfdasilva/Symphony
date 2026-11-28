#include "../Patterns.h"
#include "../Utils/WaveGen.h"

#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudTypes.h"

#include <algorithm>

using namespace mlir;
using namespace mlir::aud;

namespace {

WaveShape shapeOfHigher(OscOp lhs, OscOp rhs) {
  double fl = lhs.getFreqAttr().getValueAsDouble();
  double fr = rhs.getFreqAttr().getValueAsDouble();
  return (fl >= fr ? lhs : rhs).getShape();
}

struct AvgLowering : OpConversionPattern<AvgOp> {
  AvgLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<AvgOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(AvgOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    auto lhs = op.getLhs().getDefiningOp<OscOp>();
    auto rhs = op.getRhs().getDefiningOp<OscOp>();
    if (!lhs || !rhs)
      return rw.notifyMatchFailure(op, "avg operands must be produced by aud.osc");

    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    double fl = lhs.getFreqAttr().getValueAsDouble();
    double fr = rhs.getFreqAttr().getValueAsDouble();
    double k = ((fl + fr) / 2.0) / sampleRate; // corrigido: sem 2π

    Value out = allocAndFillWave(rw, op.getLoc(), ty, shapeOfHigher(lhs, rhs), k,
                                 ty.getDimSize(0));
    rw.replaceOp(op, out);
    return success();
  }

private:
  double sampleRate;
};

struct MinLowering : OpConversionPattern<MinOp> {
  MinLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<MinOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(MinOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    auto lhs = op.getLhs().getDefiningOp<OscOp>();
    auto rhs = op.getRhs().getDefiningOp<OscOp>();
    if (!lhs || !rhs)
      return rw.notifyMatchFailure(op, "min operands must be produced by aud.osc");

    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    double hz = std::min(lhs.getFreqAttr().getValueAsDouble(),
                         rhs.getFreqAttr().getValueAsDouble());

    Value out = allocAndFillWave(rw, op.getLoc(), ty, shapeOfHigher(lhs, rhs),
                                 hz / sampleRate, ty.getDimSize(0));
    rw.replaceOp(op, out);
    return success();
  }

private:
  double sampleRate;
};

struct MaxLowering : OpConversionPattern<MaxOp> {
  MaxLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<MaxOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(MaxOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    auto lhs = op.getLhs().getDefiningOp<OscOp>();
    auto rhs = op.getRhs().getDefiningOp<OscOp>();
    if (!lhs || !rhs)
      return rw.notifyMatchFailure(op, "max operands must be produced by aud.osc");

    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    double hz = std::max(lhs.getFreqAttr().getValueAsDouble(),
                         rhs.getFreqAttr().getValueAsDouble());

    Value out = allocAndFillWave(rw, op.getLoc(), ty, shapeOfHigher(lhs, rhs),
                                 hz / sampleRate, ty.getDimSize(0));
    rw.replaceOp(op, out);
    return success();
  }

private:
  double sampleRate;
};

struct ClampLowering : OpConversionPattern<ClampOp> {
  ClampLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<ClampOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(ClampOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {

    auto osc = op.getFreq().getDefiningOp<OscOp>();
    if (!osc)
      return rw.notifyMatchFailure(op, "clamp operand must be produced by aud.osc");

    double lo = adaptor.getMin().convertToDouble();
    double hi = adaptor.getMax().convertToDouble();
    if (lo > hi)
      return rw.notifyMatchFailure(op, "min greater than max");

    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    double hz = std::clamp(osc.getFreqAttr().getValueAsDouble(), lo, hi);

    Value out = allocAndFillWave(rw, op.getLoc(), ty, osc.getShape(),
                                 hz / sampleRate, ty.getDimSize(0));
    rw.replaceOp(op, out);
    return success();
  }

private:
  double sampleRate;
};

} // namespace

void mlir::aud::populateAudCombinatorPatterns(const TypeConverter &tc,
                                              RewritePatternSet &patterns,
                                              double sampleRate) {
  patterns.add<AvgLowering, MinLowering, MaxLowering, ClampLowering>(
      tc, patterns.getContext(), sampleRate);
}