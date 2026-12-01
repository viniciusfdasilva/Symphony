// Nokia tune (Gran Vals) - 13 notas, 146400 amostras = 3.05 s a 48000 Hz
func.func @fx() -> !aud.sig<f32, 146400> attributes {llvm.emit_c_interface} {
  %n0 = aud.osc {freq = 1318.51 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // E6
  %n1 = aud.osc {freq = 1174.66 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // D6
  %n2 = aud.osc {freq = 739.99 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>   // F#5
  %n3 = aud.osc {freq = 830.61 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>   // G#5
  %n4 = aud.osc {freq = 1108.73 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // C#6
  %n5 = aud.osc {freq = 987.77 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // B5
  %n6 = aud.osc {freq = 587.33 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>   // D5
  %n7 = aud.osc {freq = 659.26 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>   // E5
  %n8 = aud.osc {freq = 987.77 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // B5
  %n9 = aud.osc {freq = 880.00 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // A5
  %n10 = aud.osc {freq = 554.37 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>   // C#5
  %n11 = aud.osc {freq = 659.26 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>   // E5
  %n12 = aud.osc {freq = 880.00 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 38400>   // A5
  %out = aud.concat %n0, %n1, %n2, %n3, %n4, %n5, %n6, %n7, %n8, %n9, %n10, %n11, %n12
      : !aud.sig<f32, 6000>, !aud.sig<f32, 6000>, !aud.sig<f32, 12000>, !aud.sig<f32, 12000>, !aud.sig<f32, 6000>, !aud.sig<f32, 6000>, !aud.sig<f32, 12000>, !aud.sig<f32, 12000>, !aud.sig<f32, 6000>, !aud.sig<f32, 6000>, !aud.sig<f32, 12000>, !aud.sig<f32, 12000>, !aud.sig<f32, 38400> -> !aud.sig<f32, 146400>
  return %out : !aud.sig<f32, 146400>
}
