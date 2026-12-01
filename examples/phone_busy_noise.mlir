func.func @fx() -> !aud.sig<f32, 96000> attributes {llvm.emit_c_interface} {
  %a        = aud.osc {freq = 480.0 : f32, shape = #aud.wave<saw>} : !aud.sig<f32, 96000>
  %b        = aud.osc {freq = 620.0 : f32, shape = #aud.wave<saw>} : !aud.sig<f32, 96000>
  %cluster  = aud.add %a, %b : !aud.sig<f32, 96000>
  return %cluster : !aud.sig<f32, 96000>
}
