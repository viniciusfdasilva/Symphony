func.func @fx() -> !aud.sig<f32, 960000> attributes {llvm.emit_c_interface} {
  %a4  = aud.osc {freq = 440.0 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 960000>
  %inv = aud.transpose %a4, 12  : !aud.sig<f32, 960000>
  return %inv : !aud.sig<f32, 960000>
}