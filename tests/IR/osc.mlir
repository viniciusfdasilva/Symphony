// Parse/print de aud.osc: todas as formas de onda e o atributo duty.
// RUN: aud-opt %s | FileCheck %s
// RUN: aud-opt %s | aud-opt | FileCheck %s

// CHECK-LABEL: func.func @shapes
func.func @shapes() -> !aud.sig<f32, 16> {
  // CHECK: aud.osc
  // CHECK-DAG: shape = #aud.wave<sine>
  // CHECK-DAG: freq = 4.400000e+02 : f32
  %a = aud.osc {shape = #aud.wave<sine>, freq = 440.0 : f32} : !aud.sig<f32, 16>
  // CHECK: aud.osc
  // CHECK-DAG: shape = #aud.wave<square>
  %b = aud.osc {shape = #aud.wave<square>, freq = 440.0 : f32} : !aud.sig<f32, 16>
  // CHECK: aud.osc
  // CHECK-DAG: shape = #aud.wave<saw>
  %c = aud.osc {shape = #aud.wave<saw>, freq = 440.0 : f32} : !aud.sig<f32, 16>
  // CHECK: aud.osc
  // CHECK-DAG: shape = #aud.wave<triangle>
  %d = aud.osc {shape = #aud.wave<triangle>, freq = 440.0 : f32} : !aud.sig<f32, 16>
  // CHECK: aud.osc
  // CHECK-DAG: shape = #aud.wave<pulse>
  %e = aud.osc {shape = #aud.wave<pulse>, freq = 440.0 : f32} : !aud.sig<f32, 16>
  return %e : !aud.sig<f32, 16>
}

// CHECK-LABEL: func.func @pulse_duty
func.func @pulse_duty() -> !aud.sig<f32, 16> {
  // CHECK: aud.osc
  // CHECK-DAG: shape = #aud.wave<pulse>
  // CHECK-DAG: duty = 2.500000e-01 : f32
  %p = aud.osc {shape = #aud.wave<pulse>, freq = 440.0 : f32, duty = 0.25 : f32} : !aud.sig<f32, 16>
  return %p : !aud.sig<f32, 16>
}
