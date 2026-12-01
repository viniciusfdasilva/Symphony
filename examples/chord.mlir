func.func @fx() -> !aud.sig<f32, __N__> attributes {llvm.emit_c_interface} {
  %a4       = aud.osc {shape = #aud.wave<sine>, freq = 440.0  : f32} : !aud.sig<f32, __N__>
  %c5_sharp = aud.osc {shape = #aud.wave<sine>, freq = 554.37 : f32} : !aud.sig<f32, __N__>
  %e5       = aud.osc {shape = #aud.wave<sine>, freq = 659.25 : f32} : !aud.sig<f32, __N__>
  %cluster  = aud.add %a4, %c5_sharp : !aud.sig<f32, __N__>
  %sum      = aud.add %cluster, %e5 : !aud.sig<f32, __N__>
  %chord    = aud.gain %sum {db = -10.0 : f32} : !aud.sig<f32, __N__>
  return %chord : !aud.sig<f32, __N__>
}