// Lowering de aud.env: gain = min(1, i/A, (N-1-i)/R).
// RUN: aud-opt %s --convert-aud-to-std="sample-rate=48000" | FileCheck %s --implicit-check-not=aud.

// CHECK-LABEL: func.func @env_both_ramps
func.func @env_both_ramps(%x: !aud.sig<f32, 8>) -> !aud.sig<f32, 8> {
  // CHECK: memref.alloc() : memref<8xf32>
  // CHECK: scf.for
  // CHECK: arith.divf
  // CHECK: arith.minnumf
  // CHECK: arith.divf
  // CHECK: arith.minnumf
  // CHECK: arith.mulf
  // CHECK: memref.store
  %y = aud.env %x, 0.01, 0.02 : !aud.sig<f32, 8>
  return %y : !aud.sig<f32, 8>
}

// Só ataque: uma rampa, um minnumf.
// CHECK-LABEL: func.func @env_attack_only
func.func @env_attack_only(%x: !aud.sig<f32, 8>) -> !aud.sig<f32, 8> {
  // CHECK: scf.for
  // CHECK: arith.divf
  // CHECK: arith.minnumf
  // CHECK-NOT: arith.minnumf
  // CHECK: arith.mulf
  %y = aud.env %x, 0.01, 0.0 : !aud.sig<f32, 8>
  return %y : !aud.sig<f32, 8>
}
