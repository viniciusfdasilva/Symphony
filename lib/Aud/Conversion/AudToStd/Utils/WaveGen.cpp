#include "WaveGen.h"
#include "LoopBuilder.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Math/IR/Math.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"

#include "llvm/Support/ErrorHandling.h"
#include <cmath>

using namespace mlir;
using namespace mlir::aud;

Value mlir::aud::generateWave(WaveShape shape, Value k, OpBuilder &b,
                              Location l, Value i) {
  auto cst = [&](double v) -> Value {
    return arith::ConstantOp::create(b, l, b.getF32FloatAttr(v));
  };

  auto frac = [&](Value x) -> Value {
    return arith::SubFOp::create(b, l, x, math::FloorOp::create(b, l, x));
  };

  Value iI = arith::IndexCastOp::create(b, l, b.getI64Type(), i);
  Value iF = arith::SIToFPOp::create(b, l, b.getF32Type(), iI);
  Value p = frac(arith::MulFOp::create(b, l, iF, k));

  switch (shape) {
  case WaveShape::Sine: {
    Value x = arith::MulFOp::create(b, l, p, cst(2.0 * M_PI));
    return math::SinOp::create(b, l, x);
  }

  case WaveShape::Square: {
    Value lt = arith::CmpFOp::create(b, l, arith::CmpFPredicate::OLT, p, cst(0.5));
    return arith::SelectOp::create(b, l, lt, cst(1.0), cst(-1.0));
  }

  case WaveShape::Pulse: {
    Value d = cst(0.5);
    Value lo = arith::MulFOp::create(b, l, arith::SubFOp::create(b, l, cst(1.0), d), cst(0.5));
    Value hi = arith::MulFOp::create(b, l, arith::AddFOp::create(b, l, cst(1.0), d), cst(0.5));
    Value geLo = arith::CmpFOp::create(b, l, arith::CmpFPredicate::OGE, p, lo);
    Value ltHi = arith::CmpFOp::create(b, l, arith::CmpFPredicate::OLT, p, hi);
    Value in = arith::AndIOp::create(b, l, geLo, ltHi);
    return arith::SelectOp::create(b, l, in, cst(1.0), cst(0.0));
  }

  case WaveShape::Saw: {
    Value x = arith::MulFOp::create(b, l, p, cst(2.0));
    return arith::SubFOp::create(b, l, x, cst(1.0));
  }

  case WaveShape::Triangle: {
    Value d = math::AbsFOp::create(b, l, arith::SubFOp::create(b, l, p, cst(0.5)));
    return arith::SubFOp::create(b, l, cst(1.0), arith::MulFOp::create(b, l, d, cst(4.0)));
  }
  }
  llvm_unreachable("unhandled WaveShape");
}

Value mlir::aud::allocAndFillWave(ConversionPatternRewriter &rw, Location loc,
                                  MemRefType ty, WaveShape shape,
                                  double cyclesPerSample, int64_t n) {
  Value out = memref::AllocOp::create(rw, loc, ty);
  Value kV = arith::ConstantOp::create(rw, loc, rw.getF32FloatAttr(cyclesPerSample));

  buildLoop(rw, loc, n, [&](OpBuilder &b, Location l, Value i) {
    Value s = generateWave(shape, kV, b, l, i);
    memref::StoreOp::create(b, l, s, out, ValueRange{i});
  });
  return out;
}