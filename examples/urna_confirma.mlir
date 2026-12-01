func.func @fx() -> !aud.sig<f32, 64704> attributes {llvm.emit_c_interface} {
  %a0 = aud.osc {shape = #aud.wave<sine>, freq = 2201.0 : f32} : !aud.sig<f32, 4896>
  %a  = aud.gain %a0 {db = -6.0 : f32} : !aud.sig<f32, 4896>

  %b0 = aud.osc {shape = #aud.wave<sine>, freq = 2303.0 : f32} : !aud.sig<f32, 4896>
  %b  = aud.gain %b0 {db = -7.7 : f32} : !aud.sig<f32, 4896>

  %i0 = aud.osc {shape = #aud.wave<sine>, freq = 2303.0 : f32} : !aud.sig<f32, 1056>
  %i  = aud.gain %i0 {db = -7.7 : f32} : !aud.sig<f32, 1056>

  %z  = aud.env %a, 0.0, 0.008 : !aud.sig<f32, 4896>

  %seq = aud.concat %i, %a, %b, %a, %b, %a, %b, %a, %b, %a, %b, %a, %b, %z : !aud.sig<f32, 1056>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896>, !aud.sig<f32, 4896> -> !aud.sig<f32, 64704>
  return %seq : !aud.sig<f32, 64704>
}
