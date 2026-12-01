// Lowering de aud.gain: alloc do resultado, um loop, load * ganho linear, store.
// 20 dB = fator linear 10.0.
// RUN: aud-opt %s --convert-aud-to-std="sample-rate=48000" | FileCheck %s --implicit-check-not=aud.

// CHECK-LABEL: func.func @gain_static
// CHECK-SAME: (%[[IN:[a-zA-Z0-9_]+]]: memref<8xf32>) -> memref<8xf32>
func.func @gain_static(%x: !aud.sig<f32, 8>) -> !aud.sig<f32, 8> {
  // CHECK: %[[OUT:[a-zA-Z0-9_]+]] = memref.alloc() : memref<8xf32>
  // CHECK: arith.constant 1.000000e+01 : f32
  // CHECK: scf.for
  // CHECK: memref.load %[[IN]]
  // CHECK: arith.mulf
  // CHECK: memref.store %{{.*}}, %[[OUT]]
  // CHECK: return %[[OUT]] : memref<8xf32>
  %y = aud.gain %x {db = 20.0 : f32} : !aud.sig<f32, 8>
  return %y : !aud.sig<f32, 8>
}

// Comprimento dinâmico: o tamanho do buffer vem de memref.dim do operando.
// CHECK-LABEL: func.func @gain_dynamic
// CHECK-SAME: (%[[DIN:[a-zA-Z0-9_]+]]: memref<?xf32>) -> memref<?xf32>
func.func @gain_dynamic(%x: !aud.sig<f32, ?>) -> !aud.sig<f32, ?> {
  // CHECK: %[[N:[a-zA-Z0-9_]+]] = memref.dim %[[DIN]], %{{.*}} : memref<?xf32>
  // CHECK: memref.alloc(%[[N]]) : memref<?xf32>
  // CHECK: scf.for
  // CHECK: arith.mulf
  %y = aud.gain %x {db = 20.0 : f32} : !aud.sig<f32, ?>
  return %y : !aud.sig<f32, ?>
}
