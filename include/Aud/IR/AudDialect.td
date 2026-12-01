#ifndef AUD_DIALECT
#define AUD_DIALECT

include "mlir/IR/OpBase.td"

def Aud_Dialect : Dialect {
  let name = "aud";
  let cppNamespace = "::mlir::aud";
  let useDefaultTypePrinterParser = 1;
  let useDefaultAttributePrinterParser = 1;

  let summary = "Audio signal graphs: synthesis and effects";
  let description = [{
    ## Execution model: whole buffer (offline)

    A value of type `!aud.sig<T, N>` is the complete N-sample signal,
    starting at t = 0. Every op reads whole buffers and produces a whole
    buffer, so a graph is a DAG in SSA form.

    * **State is internal.** Ops that need memory across samples (for example
      `aud.reverb`) start from zero state at sample 0, and that state never
      leaves the op. The result depends only on the operands, which is why
      such ops can still be `Pure`.
    * **No feedback between ops.** Feedback exists only inside an op.
    * **Time is lowered to samples.** The sample rate is not part of the type.
      Parameters in Hz or seconds (`freq`, `attack`, `release`, `delay`) are
      converted to samples by the conversion pass, using its `sample-rate`
      option.
    * **Length is in the type.** `!aud.sig<f32, 4800>` has 4800 samples;
      `!aud.sig<f32, ?>` has a length known only at run time.

    ## Not modeled: block streaming (real time)

    Processing a signal block by block would require the state of each
    stateful op to be an explicit operand and result (a state type threaded
    from one block to the next). Such ops would then stop being `Pure`. This
    is future work.
  }];
}

#endif // AUD_DIALECT