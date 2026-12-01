func.func @fx() -> !aud.sig<f32, 96000> attributes {llvm.emit_c_interface} {
  %a = aud.osc {
                    shape    = #aud.wave<triangle>, 
                    freq    = 440.0 : f32
               } : !aud.sig<f32, 96000>

  return %a : !aud.sig<f32, 96000>
}