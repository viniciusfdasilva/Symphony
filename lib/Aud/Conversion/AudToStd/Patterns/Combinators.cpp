#include "../Patterns.h"
#include "../Utils/PatternUtils.h"

#include "Aud/IR/AudDialect.h"
#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudTypes.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Math/IR/Math.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Transforms/DialectConversion.h"

#include <algorithm>
#include <cmath>
#include "../Utils/WaveGen.h"

using namespace mlir;
using namespace mlir::aud;

namespace {

struct AvgLowering : OpConversionPattern<AvgOp> {
  AvgLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<AvgOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(AvgOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));

    auto lhs = op.getLhs().getDefiningOp<OscOp>();
    auto rhs = op.getRhs().getDefiningOp<OscOp>();

    if (!lhs || !rhs)
      return rw.notifyMatchFailure(op, "avg operands must be produced by aud.osc");

    double freq_lhs_in_hz = lhs.getFreqAttr().getValueAsDouble();
    double freq_rhs_in_hz = rhs.getFreqAttr().getValueAsDouble();

    OscOp winner = (freq_lhs_in_hz >= freq_rhs_in_hz) ? lhs : rhs;
    WaveShape shape = winner.getShape();
    double duty = winner.getDutyAttr().getValueAsDouble();

    double avg_freq_in_hz  = static_cast<double>((freq_lhs_in_hz+freq_rhs_in_hz)/2.0);
    double step = avg_freq_in_hz / sampleRate;        // ciclos/amostra, sem 2π
    
    Value out = allocSignal(rw, loc, ty);
    Value k = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(step));

    buildLoop(rw, loc, signalLength(rw, loc, ty), [&](OpBuilder &b, Location l, Value i) {
      Value s = generate_sound(shape, k, b, l, i, duty);
      memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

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
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    auto lhs = op.getLhs().getDefiningOp<OscOp>();
    auto rhs = op.getRhs().getDefiningOp<OscOp>();

    if (!lhs || !rhs)
      return rw.notifyMatchFailure(op, "min operands must be produced by aud.osc");

    double freq_lhs_in_hz = lhs.getFreqAttr().getValueAsDouble();
    double freq_rhs_in_hz = rhs.getFreqAttr().getValueAsDouble();

    OscOp winner = (freq_lhs_in_hz >= freq_rhs_in_hz) ? lhs : rhs;
    WaveShape shape = winner.getShape();
    double duty = winner.getDutyAttr().getValueAsDouble();
    double min_freq_in_hz  = static_cast<double>(std::min(freq_lhs_in_hz, freq_rhs_in_hz));
    
    double k = min_freq_in_hz / sampleRate;
    Value out = allocSignal(rw, loc, ty);
    Value kV  = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(k));

    buildLoop(rw, loc, signalLength(rw, loc, ty), [&](OpBuilder &b, Location l, Value i) {
      Value s = generate_sound(shape, kV, b, l, i, duty);
      memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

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
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));

    auto lhs = op.getLhs().getDefiningOp<OscOp>();
    auto rhs = op.getRhs().getDefiningOp<OscOp>();
    if (!lhs || !rhs)
      return rw.notifyMatchFailure(op, "max operands must be produced by aud.osc");

    double freqLhs = lhs.getFreqAttr().getValueAsDouble();
    double freqRhs = rhs.getFreqAttr().getValueAsDouble();

    OscOp winner = (freqLhs >= freqRhs) ? lhs : rhs;
    WaveShape shape = winner.getShape();
    double duty = winner.getDutyAttr().getValueAsDouble();
    double maxFreqHz = std::max(freqLhs, freqRhs);

    double k = maxFreqHz / sampleRate;                  // ciclos/amostra, sem 2π

    Value out = allocSignal(rw, loc, ty);
    Value kV  = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(k));

    buildLoop(rw, loc, signalLength(rw, loc, ty),
              [&](OpBuilder &b, Location l, Value i) {
      Value s = generate_sound(shape, kV, b, l, i, duty);
      memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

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
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));

    // o sinal de entrada precisa vir direto de uma aud.osc
    auto osc = op.getInput().getDefiningOp<OscOp>();
    if (!osc)
      return rw.notifyMatchFailure(op, "clamp operand must be produced by aud.osc");

    WaveShape shape = osc.getShape();                         // shape vem da osc
    double duty = osc.getDutyAttr().getValueAsDouble();
    double freqHz   = osc.getFreqAttr().getValueAsDouble();

    double lo = adaptor.getMin().convertToDouble();
    double hi = adaptor.getMax().convertToDouble();
    if (lo > hi)
      return rw.notifyMatchFailure(op, "min greater than max");

    double clampedHz = std::clamp(freqHz, lo, hi);
    double k = clampedHz / sampleRate;                        // ciclos/amostra, sem 2π

    Value out = allocSignal(rw, loc, ty);
    Value kV  = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(k));

    buildLoop(rw, loc, signalLength(rw, loc, ty),
              [&](OpBuilder &b, Location l, Value i) {
      Value s = generate_sound(shape, kV, b, l, i, duty);
      memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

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