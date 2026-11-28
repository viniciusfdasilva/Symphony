#include "../Patterns.h"
#include "../Utils/LoopBuilder.h"

#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudTypes.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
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
    Value out = memref::AllocOp::create(rw, loc, ty);

    double db = op.getDbAttr().getValueAsDouble();
    double lin = std::pow(10.0, db / 20.0);
    Value g = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(lin));
    Value in = adaptor.getInput();

    buildLoop(rw, loc, ty.getDimSize(0), [&](OpBuilder &b, Location l, Value i) {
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

    // tamanho lido do operando (index)
    Value n = memref::DimOp::create(rw, loc, lhs, 0);
    Value out = memref::AllocOp::create(rw, loc, ty, ValueRange{n});

    buildLoop(rw, loc, ty.getDimSize(0), [&](OpBuilder &b, Location l, Value i) {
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

  LogicalResult
  matchAndRewrite(SubOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out = memref::AllocOp::create(rw, loc, ty);
    Value lhs = adaptor.getLhs(), rhs = adaptor.getRhs();

    buildLoop(rw, loc, ty.getDimSize(0), [&](OpBuilder &b, Location l, Value i) {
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

  LogicalResult
  matchAndRewrite(MulOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out = memref::AllocOp::create(rw, loc, ty);
    Value freq = adaptor.getFreq();
    float factor = static_cast<float>(adaptor.getFactor().convertToDouble());
    Value k = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(factor));

    buildLoop(rw, loc, ty.getDimSize(0), [&](OpBuilder &b, Location l, Value i) {
      Value x = memref::LoadOp::create(b, l, freq, ValueRange{i});
      Value y = arith::MulFOp::create(b, l, x, k);
      memref::StoreOp::create(b, l, y, out, ValueRange{i});
    });

    rw.replaceOp(op, out);
    return success();
  }
};

struct DivLowering : OpConversionPattern<DivOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult
  matchAndRewrite(DivOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    Location loc = op.getLoc();
    auto ty = cast<MemRefType>(getTypeConverter()->convertType(op.getType()));
    Value out = memref::AllocOp::create(rw, loc, ty);
    Value freq = adaptor.getFreq();
    float factor = static_cast<float>(adaptor.getFactor().convertToDouble());
    Value k = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(factor));

    buildLoop(rw, loc, ty.getDimSize(0), [&](OpBuilder &b, Location l, Value i) {
      Value x = memref::LoadOp::create(b, l, freq, ValueRange{i});
      Value y = arith::DivFOp::create(b, l, x, k);
      memref::StoreOp::create(b, l, y, out, ValueRange{i});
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