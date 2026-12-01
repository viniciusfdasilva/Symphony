#ifndef AUD_OPS
#define AUD_OPS

include "mlir/IR/OpBase.td"
include "mlir/Interfaces/SideEffectInterfaces.td"
include "mlir/Interfaces/InferTypeOpInterface.td"
include "Aud/IR/AudDialect.td"
include "Aud/IR/AudTypes.td"
include "Aud/IR/AudEnum.td"

class Aud_Op<string mnemonic, list<Trait> traits = []> :
    Op<Aud_Dialect, mnemonic, traits>;

def Aud_GainOp : Aud_Op<"gain", [Pure, SameOperandsAndResultType]> {
  let summary = "Multiplies the signal by a gain given in dB";
  let arguments = (ins Aud_SigType:$input, F32Attr:$db);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$input attr-dict `:` type($output)";
}

def Aud_AddOp : Aud_Op<"add", [Pure, Commutative, SameOperandsAndResultType]> {
  let summary = "Sample-wise sum of two signals";
  let arguments = (ins Aud_SigType:$lhs, Aud_SigType:$rhs);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($output)";
}

def Aud_SubOp : Aud_Op<"sub", [Pure, SameOperandsAndResultType]>{
  let summary   = "Sample-wise subtract two signals";
  let arguments = (ins Aud_SigType:$lhs, Aud_SigType:$rhs);
  let results   = (outs Aud_SigType:$output);
  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($output)"; 
}   

def Aud_MulOp : Aud_Op<"mul", [Pure, SameOperandsAndResultType]> {
  let summary = "Multiplies a signal by a constant (linear) factor";
  let arguments = (ins Aud_SigType:$input, F32Attr:$factor);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$input `,` $factor attr-dict `:` type($output)";
}

def Aud_DivOp : Aud_Op<"div", [Pure, SameOperandsAndResultType]> {
  let summary = "Division of a signal by a constant (linear) factor";
  let arguments = (ins Aud_SigType:$input, F32Attr:$factor);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$input `,` $factor attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_TransposeOp : Aud_Op<"transpose", [Pure, SameOperandsAndResultType]> {
  let summary   = "Oscillator transposed by a number of semitones";
  let description = [{
    The operand must be produced by `aud.osc`. The result is an oscillator
    with the same shape and duty and frequency `f * 2^(semitone / 12)`.
  }];
  let arguments = (ins Aud_SigType:$input, I32Attr:$semitone);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$input `,` $semitone attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_AvgOp : Aud_Op<"avg", [Pure, SameOperandsAndResultType]> {
  let summary   = "Oscillator whose frequency is the average of the two operands' frequencies";
  let description = [{
    Both operands must be produced by `aud.osc`. The result inherits the
    shape and duty of the operand with the higher frequency (`lhs` on a tie).
  }];
  let arguments = (ins Aud_SigType:$lhs, Aud_SigType:$rhs);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_MinOp : Aud_Op<"min", [Pure, SameOperandsAndResultType]> {
  let summary   = "Oscillator with the lower frequency of the two operands";
  let description = [{
    Both operands must be produced by `aud.osc`. The result inherits the
    shape and duty of the operand with the higher frequency (`lhs` on a tie).
  }];
  let arguments = (ins Aud_SigType:$lhs, Aud_SigType:$rhs);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_MaxOp : Aud_Op<"max", [Pure, SameOperandsAndResultType]> {
  let summary   = "Oscillator with the higher frequency of the two operands";
  let description = [{
    Both operands must be produced by `aud.osc`. The result inherits the
    shape and duty of the operand with the higher frequency (`lhs` on a tie).
  }];
  let arguments = (ins Aud_SigType:$lhs, Aud_SigType:$rhs);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_ClampOp : Aud_Op<"clamp", [Pure, SameOperandsAndResultType]> {
  let summary   = "Oscillator whose frequency is clamped to [min, max] Hz";
  let description = [{
    The operand must be produced by `aud.osc`; `min` and `max` are
    frequencies in Hz (`max >= min`). The result keeps the shape and duty of
    the operand.
  }];
  let arguments = (ins Aud_SigType:$input, F32Attr:$min, F32Attr:$max);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$input `,` $min `,` $max attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_ReverbOp : Aud_Op<"reverb", [Pure, SameOperandsAndResultType]> {
  let summary   = "Reverb from signal";
  let description = [{
    Feedback delay line: each output sample adds `decay` times the output
    from `delay` seconds earlier (zero initial state). `delay` must be
    positive and `decay` in [0, 1), so the feedback is stable.

    The op keeps state across samples, but under the dialect's whole-buffer
    model that state is internal and starts at zero, so the result depends
    only on the operand: that is why the op is `Pure`. If block streaming is
    ever added, this op must take and return its state explicitly and stop
    being `Pure`.

    There is no lowering for this op yet.
  }];
  let arguments = (ins Aud_SigType:$input, F32Attr:$delay, F32Attr:$decay);
  let results   = (outs Aud_SigType:$output);
  let assemblyFormat = "$input `,` $delay `,` $decay attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_OscOp : Aud_Op<"osc", [Pure]> {
  let summary = "Oscillator (MVP: stateless, starts at phase 0)";
  let description = [{
    Generates a signal with the given waveform and frequency (Hz).
    The number of samples is the length of the result type, which must be
    static (e.g. `!aud.sig<f32, 4800>`).

    `duty` (default 0.5, range (0, 1)) is the fraction of each period the
    `pulse` shape stays at 1; it is ignored by the other shapes.
  }];
  let arguments = (ins Aud_WaveShapeAttr:$shape, F32Attr:$freq,
                       DefaultValuedAttr<F32Attr, "0.5">:$duty);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_EnvOp : Aud_Op<"env", [Pure, SameOperandsAndResultType]> {
  let summary = "Linear attack/release envelope (removes clicks at the ends)";
  let description = [{
    Multiplies the signal by a trapezoidal gain: it rises linearly from 0 to 1
    over `attack` seconds at the start, stays at 1, and falls linearly to 0
    over `release` seconds at the end. With a ramp time above 0, the first
    (resp. last) sample is exactly 0. A time of 0 disables that ramp. If
    `attack + release` is longer than the signal, the ramps meet and the gain
    peaks below 1.

    Times are converted to samples with the `sample-rate` of the conversion
    pass.
  }];
  let arguments = (ins Aud_SigType:$input, F32Attr:$attack, F32Attr:$release);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$input `,` $attack `,` $release attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_SilenceOp : Aud_Op<"silence", [Pure]> {
  let summary = "Signal of zeros (a pause)";
  let description = [{
    The number of samples is the length of the result type, which must be
    static (e.g. `!aud.sig<f32, 4800>`).
  }];
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "attr-dict `:` type($output)";
  let hasVerifier = 1;
}

def Aud_ConcatOp : Aud_Op<"concat", [Pure]> {
  let summary = "Plays the operands one after another";
  let description = [{
    The result has the samples of the first operand, followed by those of the
    second, and so on. All signals must have the same element type. The result
    length is the sum of the operand lengths, or `?` if any operand length is
    dynamic.

    ```mlir
    %c = aud.concat %a, %b : !aud.sig<f32, 4>, !aud.sig<f32, 8> -> !aud.sig<f32, 12>
    ```
  }];
  let arguments = (ins Variadic<Aud_SigType>:$inputs);
  let results = (outs Aud_SigType:$output);
  let assemblyFormat = "$inputs attr-dict `:` type($inputs) `->` type($output)";
  let hasVerifier = 1;
}

#endif // AUD_OPS