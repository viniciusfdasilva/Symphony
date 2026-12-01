// Parse/print de aud.silence, aud.env e aud.concat.
// RUN: aud-opt %s | FileCheck %s
// RUN: aud-opt %s | aud-opt | FileCheck %s

// CHECK-LABEL: func.func @sequence
func.func @sequence() -> !aud.sig<f32, 12> {
  // CHECK: aud.silence : !aud.sig<f32,{{ *}}4>
  %s = aud.silence : !aud.sig<f32, 4>
  %o = aud.osc {shape = #aud.wave<sine>, freq = 440.0 : f32} : !aud.sig<f32, 8>
  // CHECK: aud.env
  // CHECK-SAME: : !aud.sig<f32,{{ *}}8>
  %e = aud.env %o, 0.01, 0.02 : !aud.sig<f32, 8>
  // CHECK: aud.concat
  // CHECK-SAME: : !aud.sig<f32,{{ *}}4>, !aud.sig<f32,{{ *}}8> -> !aud.sig<f32,{{ *}}12>
  %c = aud.concat %s, %e : !aud.sig<f32, 4>, !aud.sig<f32, 8> -> !aud.sig<f32, 12>
  return %c : !aud.sig<f32, 12>
}

// Concatenação com comprimento dinâmico.
// CHECK-LABEL: func.func @concat_dynamic
func.func @concat_dynamic(%a: !aud.sig<f32, ?>, %b: !aud.sig<f32, 8>) -> !aud.sig<f32, ?> {
  // CHECK: aud.concat
  // CHECK-SAME: -> !aud.sig<f32,{{ *}}?>
  %c = aud.concat %a, %b : !aud.sig<f32, ?>, !aud.sig<f32, 8> -> !aud.sig<f32, ?>
  return %c : !aud.sig<f32, ?>
}
