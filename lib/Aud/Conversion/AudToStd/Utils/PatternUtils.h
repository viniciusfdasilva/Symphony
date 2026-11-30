#ifndef AUD_CONVERSION_PATTERN_UTILS_H
#define AUD_CONVERSION_PATTERN_UTILS_H

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/BuiltinTypes.h"

namespace mlir::aud {

// for i in [0, n) { body(i) }   -- n pode ser dinâmico (Value de tipo index)
template <typename BodyFn>
void buildLoop(OpBuilder &b, Location loc, Value n, BodyFn body) {
  Value c0 = arith::ConstantIndexOp::create(b, loc, 0);
  Value c1 = arith::ConstantIndexOp::create(b, loc, 1);
  scf::ForOp::create(b, loc, c0, n, c1, ValueRange{},
                     [&](OpBuilder &nb, Location l, Value i, ValueRange) {
                       body(nb, l, i);
                       scf::YieldOp::create(nb, l);
                     });
}

// Comprimento do sinal como `index`: constante se o tipo é estático,
// memref.dim do operando de referência (`like`) se é dinâmico.
inline Value signalLength(OpBuilder &b, Location loc, MemRefType ty,
                          Value like = Value()) {
  if (!ty.isDynamicDim(0))
    return arith::ConstantIndexOp::create(b, loc, ty.getDimSize(0));
  assert(like && "sinal com comprimento dinamico precisa de operando de referencia");
  return memref::DimOp::create(b, loc, like, 0);
}

// Único ponto de alocação do lowering. Se for trocar alloc por alloca,
// ou por um buffer pré-alocado, é aqui.
inline Value allocSignal(OpBuilder &b, Location loc, MemRefType ty,
                         Value like = Value()) {
  if (!ty.isDynamicDim(0))
    return memref::AllocOp::create(b, loc, ty);
  return memref::AllocOp::create(b, loc, ty,
                                 ValueRange{signalLength(b, loc, ty, like)});
}

} // namespace mlir::aud

#endif // AUD_CONVERSION_PATTERN_UTILS_H