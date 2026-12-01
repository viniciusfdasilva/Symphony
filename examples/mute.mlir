func.func @fx() -> !aud.sig<f32, __N__> attributes {llvm.emit_c_interface} {
  %a = aud.osc {freq = 220.0 : f32, shape = #aud.wave<pulse>} : !aud.sig<f32, __N__>
  %d = aud.sub %a, %a : !aud.sig<f32, __N__>
  return %d : !aud.sig<f32, __N__>
}
