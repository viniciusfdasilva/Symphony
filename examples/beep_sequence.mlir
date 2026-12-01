// Sequência: beep curto (0,1 s) + pausa (0,1 s) + beep longo (0,4 s)
// = 4800 + 4800 + 19200 = 28800 amostras a 48 kHz.
// A frequência de 1000 Hz é só um exemplo, não é a do som da urna.
// Os envelopes (5 ms de ataque, 10-20 ms de liberação) tiram o clique.
//
//   scripts/play.py none examples/beep_sequence.mlir
// (o comprimento vem dos tipos; este arquivo não usa __N__)
func.func @fx() -> !aud.sig<f32, 28800> attributes {llvm.emit_c_interface} {
  %s0  = aud.osc {shape = #aud.wave<sine>, freq = 1000.0 : f32} : !aud.sig<f32, 4800>
  %s1  = aud.env %s0, 0.005, 0.01 : !aud.sig<f32, 4800>

  %gap = aud.silence : !aud.sig<f32, 4800>

  %l0  = aud.osc {shape = #aud.wave<sine>, freq = 1000.0 : f32} : !aud.sig<f32, 19200>
  %l1  = aud.env %l0, 0.005, 0.02 : !aud.sig<f32, 19200>

  %seq = aud.concat %s1, %gap, %l1
         : !aud.sig<f32, 4800>, !aud.sig<f32, 4800>, !aud.sig<f32, 19200>
         -> !aud.sig<f32, 28800>

  %out = aud.gain %seq {db = -6.0 : f32} : !aud.sig<f32, 28800>
  return %out : !aud.sig<f32, 28800>
}
