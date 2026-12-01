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

using namespace mlir;
using namespace mlir::aud;

namespace {

struct GainLowering : OpConversionPattern<GainOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult
  matchAndRewrite(GainOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out = allocSignal(rw, loc, ty, adaptor.getInput());

    double db = op.getDbAttr().getValueAsDouble();
    double lin = std::pow(10.0, db / 20.0);
    Value g = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(lin));
    Value in = adaptor.getInput();

    buildLoop(rw, loc, signalLength(rw, loc, ty, adaptor.getInput()), [&](OpBuilder &b, Location l, Value i) {
      Value x = memref::LoadOp::create(b, l, in, ValueRange{i});
      Value y = arith::MulFOp::create(b, l, x, g);
      memref::StoreOp::create(b, l, y, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }
};

struct AddLowering : OpConversionPattern<AddOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult
  matchAndRewrite(AddOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value lhs = adaptor.getLhs(), rhs = adaptor.getRhs();

    Value out = allocSignal(rw, loc, ty, lhs);

    buildLoop(rw, loc, signalLength(rw, loc, ty, lhs), [&](OpBuilder &b, Location l, Value i) {
      Value a = memref::LoadOp::create(b, l, lhs, ValueRange{i});
      Value c = memref::LoadOp::create(b, l, rhs, ValueRange{i});
      Value s = arith::AddFOp::create(b, l, a, c);
      memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }
};

struct SubLowering : OpConversionPattern<SubOp> {
  using OpConversionPattern::OpConversionPattern;
  
  LogicalResult matchAndRewrite(SubOp op, OpAdaptor adaptor, ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out = allocSignal(rw, loc, ty, adaptor.getLhs());
    Value lhs = adaptor.getLhs(), rhs = adaptor.getRhs();

    buildLoop(rw, loc, signalLength(rw, loc, ty, adaptor.getLhs()), [&](OpBuilder &b, Location l, Value i) {
      Value a = memref::LoadOp::create(b, l, lhs, ValueRange{i});
      Value c = memref::LoadOp::create(b, l, rhs, ValueRange{i});
      Value s = arith::SubFOp::create(b, l, a, c);
      memref::StoreOp::create(b, l, s, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }
};

struct MulLowering : OpConversionPattern<MulOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult matchAndRewrite(MulOp op, OpAdaptor adaptor, ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out      = allocSignal(rw, loc, ty, adaptor.getInput());
    Value freq     = adaptor.getInput();
    float factor = static_cast<float>(adaptor.getFactor().convertToDouble());
    Value k = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(factor));
    
    buildLoop(rw, loc, signalLength(rw, loc, ty, adaptor.getInput()), [&](OpBuilder &b, Location l, Value i){
      Value x = memref::LoadOp::create(b,l, freq, ValueRange{i});
      Value y = arith::MulFOp::create(b, l, x, k);
      memref::StoreOp::create(b, l, y, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }
};

struct DivLowering : OpConversionPattern<DivOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult matchAndRewrite(DivOp op, OpAdaptor adaptor, ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();

    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out  = allocSignal(rw, loc, ty, adaptor.getInput());
    Value freq = adaptor.getInput();
    float factor = static_cast<float>(adaptor.getFactor().convertToDouble());
    Value k = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(factor));

    buildLoop(rw, loc, signalLength(rw, loc, ty, adaptor.getInput()), [&](OpBuilder &b, Location l, Value i){
      Value x = memref::LoadOp::create(b, l, freq, ValueRange{i});
      Value y = arith::DivFOp::create(b, l, x, k);
      memref::StoreOp::create(b,l,y,out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }
};

} // namespace

void mlir::aud::populateAudArithmeticPatterns(const TypeConverter &tc,
                                              RewritePatternSet &patterns) {
  patterns.add<GainLowering, AddLowering, SubLowering, MulLowering, DivLowering>(
      tc, patterns.getContext());
}