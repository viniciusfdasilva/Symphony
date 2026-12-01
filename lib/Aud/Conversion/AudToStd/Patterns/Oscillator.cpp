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

struct TransposeLowering : OpConversionPattern<TransposeOp> {
  TransposeLowering(const TypeConverter &tc, MLIRContext *ctx, double sampleRate)
      : OpConversionPattern<TransposeOp>(tc, ctx), sampleRate(sampleRate) {}

  LogicalResult
  matchAndRewrite(TransposeOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();

    auto osc = op.getInput().getDefiningOp<OscOp>();
    if (!osc)
      return rw.notifyMatchFailure(op, "input must come directly from aud.osc");

    WaveShape shape = osc.getShape();
    double duty = osc.getDutyAttr().getValueAsDouble();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out = allocSignal(rw, loc, ty);

    int32_t semitone = op.getSemitone();
    double newHz = osc.getFreq().convertToDouble() * std::pow(2.0, semitone / 12.0);
    double step = newHz / sampleRate;                 // ciclos/amostra, sem 2π
    Value k = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(step));

    buildLoop(rw, loc, signalLength(rw, loc, ty),
              [&](OpBuilder &b, Location l, Value i) {
                Value s = generate_sound(shape, k, b, l, i, duty);
                memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }

  private:
    double sampleRate;
};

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
    double duty = op.getDutyAttr().getValueAsDouble();

    // O comprimento vem do tipo de resultado (OscOp::verify garante tipo estático).
    Value out = allocSignal(rw, loc, ty);

    double k = freq / sampleRate;
    Value kV = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(k));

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

} // namespace

void mlir::aud::populateAudOscillatorPatterns(const TypeConverter &tc,
                                              RewritePatternSet &patterns,
                                              double sampleRate) {
  patterns.add<OscLowering, TransposeLowering>(tc, patterns.getContext(),
                                               sampleRate);
}