#pragma once

#include "Aud/IR/AudOps.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/IR/Builders.h"
#include "mlir/Transforms/DialectConversion.h"

namespace mlir::aud {

/// Gera a amostra i de uma onda. `k` é a frequência em ciclos/amostra
/// (freqHz / sampleRate), SEM o fator 2π.
Value generateWave(WaveShape shape, Value k, OpBuilder &b, Location l, Value i);

/// Aloca um buffer do tipo `ty` e o preenche com `n` amostras da onda.
/// `cyclesPerSample` = freqHz / sampleRate.
Value allocAndFillWave(ConversionPatternRewriter &rw, Location loc,
                       MemRefType ty, WaveShape shape, double cyclesPerSample,
                       int64_t n);

} // namespace mlir::aud