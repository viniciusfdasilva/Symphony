#pragma once

#include "mlir/Transforms/DialectConversion.h"

namespace mlir::aud {

/// Gain, Add, Sub, Mul, Div
void populateAudArithmeticPatterns(const TypeConverter &tc, RewritePatternSet &patterns);

/// Osc, Transpose
void populateAudOscillatorPatterns(const TypeConverter &tc, RewritePatternSet &patterns, double sampleRate);

/// Avg, Min, Max, Clamp
void populateAudCombinatorPatterns(const TypeConverter &tc, RewritePatternSet &patterns, double sampleRate);

/// Env (attack/release em segundos -> amostras)
void populateAudEnvelopePatterns(const TypeConverter &tc, RewritePatternSet &patterns, double sampleRate);

/// Concat, Silence
void populateAudSequencePatterns(const TypeConverter &tc, RewritePatternSet &patterns);

/// UnrealizedConversionCast
void populateAudCastPatterns(const TypeConverter &tc, RewritePatternSet &patterns);

} // namespace mlir::aud