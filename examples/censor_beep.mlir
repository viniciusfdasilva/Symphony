func.func @fx() -> !aud.sig<f32, __N__> attributes {llvm.emit_c_interface} {
  %censor_freq = aud.osc {shape = #aud.wave<sine>, freq = 1000.0 : f32} : !aud.sig<f32, __N__>
  return %censor_freq : !aud.sig<f32, __N__>
}