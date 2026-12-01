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

#endif // AUD_OPS