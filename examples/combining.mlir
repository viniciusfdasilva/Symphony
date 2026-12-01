func.func @fx() -> !aud.sig<f32, __N__> attributes {llvm.emit_c_interface} {
  %a  = aud.osc {shape = #aud.wave<sine>, freq = 480.0 : f32} : !aud.sig<f32, __N__>
  %a1 = aud.transpose %a, 12 : !aud.sig<f32, __N__>

  %b  = aud.osc {shape = #aud.wave<sine>, freq = 620.0 : f32} : !aud.sig<f32, __N__>
  %b1 = aud.transpose %b, 12 : !aud.sig<f32, __N__>

  %r = aud.add %a1, %b1 : !aud.sig<f32, __N__>
  %o = aud.gain %r {db = -8.0 : f32} : !aud.sig<f32, __N__>
  return %o : !aud.sig<f32, __N__>
}