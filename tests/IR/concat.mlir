// Lowering de aud.concat e aud.silence.
// RUN: aud-opt %s --convert-aud-to-std="sample-rate=48000" | FileCheck %s --implicit-check-not=aud.

// CHECK-LABEL: func.func @concat_static
// CHECK-SAME: (%[[A:[a-zA-Z0-9_]+]]: memref<4xf32>, %[[B:[a-zA-Z0-9_]+]]: memref<8xf32>) -> memref<12xf32>
func.func @concat_static(%a: !aud.sig<f32, 4>, %b: !aud.sig<f32, 8>) -> !aud.sig<f32, 12> {
  // CHECK: %[[OUT:[a-zA-Z0-9_]+]] = memref.alloc() : memref<12xf32>
  // CHECK: scf.for
  // CHECK: memref.load %[[A]]
  // CHECK: arith.addi
  // CHECK: memref.store %{{.*}}, %[[OUT]]
  // CHECK: scf.for
  // CHECK: memref.load %[[B]]
  // CHECK: arith.addi
  // CHECK: memref.store %{{.*}}, %[[OUT]]
  // CHECK: return %[[OUT]] : memref<12xf32>
  %c = aud.concat %a, %b : !aud.sig<f32, 4>, !aud.sig<f32, 8> -> !aud.sig<f32, 12>
  return %c : !aud.sig<f32, 12>
}

// Com comprimento dinâmico, o tamanho do resultado é a soma dos memref.dim.
// CHECK-LABEL: func.func @concat_dynamic
func.func @concat_dynamic(%a: !aud.sig<f32, ?>, %b: !aud.sig<f32, ?>) -> !aud.sig<f32, ?> {
  // CHECK: memref.dim
  // CHECK: memref.dim
  // CHECK: arith.addi
  // CHECK: memref.alloc(%{{.*}}) : memref<?xf32>
  %c = aud.concat %a, %b : !aud.sig<f32, ?>, !aud.sig<f32, ?> -> !aud.sig<f32, ?>
  return %c : !aud.sig<f32, ?>
}

// CHECK-LABEL: func.func @silence
func.func @silence() -> !aud.sig<f32, 6> {
  // CHECK: memref.alloc() : memref<6xf32>
  // CHECK: arith.constant 0.000000e+00 : f32
  // CHECK: scf.for
  // CHECK: memref.store
  %s = aud.silence : !aud.sig<f32, 6>
  return %s : !aud.sig<f32, 6>
}
