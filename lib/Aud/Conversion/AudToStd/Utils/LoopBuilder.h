#pragma once

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/Builders.h"

namespace mlir::aud {

// Constrói: for i in [0, n) { body(i) }
// Template => precisa ficar em header.
template <typename BodyFn>
void buildLoop(OpBuilder &b, Location loc, int64_t n, BodyFn body) {
  Value c0 = arith::ConstantIndexOp::create(b, loc, 0);
  Value c1 = arith::ConstantIndexOp::create(b, loc, 1);
  Value cN = arith::ConstantIndexOp::create(b, loc, n);
  scf::ForOp::create(b, loc, c0, cN, c1, ValueRange{},
                     [&](OpBuilder &nb, Location l, Value i, ValueRange) {
                       body(nb, l, i);
                       scf::YieldOp::create(nb, l);
                     });
}

} // namespace mlir::aud