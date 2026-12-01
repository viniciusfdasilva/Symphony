#ifndef AUD_CONVERSION_WAVEGEN_H
#define AUD_CONVERSION_WAVEGEN_H

#include "Aud/IR/AudOps.h"
#include "mlir/IR/Builders.h"

namespace mlir::aud {

/// Gera a amostra `i` da forma de onda `shape`.
/// `k` = passo de fase em CICLOS por amostra (freq / sampleRate), sem 2π.
/// `duty` só afeta WaveShape::Pulse: fração do período em que vale 1 (0 < duty < 1).
Value generate_sound(WaveShape shape, Value k, OpBuilder b, Location l, Value i,
                     double duty = 0.5);

} // namespace mlir::aud

#endif // AUD_CONVERSION_WAVEGEN_H