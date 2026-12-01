// Lowering de aud.add: alloc do resultado, um loop, dois loads, addf, store.
// RUN: aud-opt %s --convert-aud-to-std="sample-rate=48000" | FileCheck %s --implicit-check-not=aud.

// CHECK-LABEL: func.func @add_static
// CHECK-SAME: (%[[A:[a-zA-Z0-9_]+]]: memref<8xf32>, %[[B:[a-zA-Z0-9_]+]]: memref<8xf32>) -> memref<8xf32>
func.func @add_static(%a: !aud.sig<f32, 8>, %b: !aud.sig<f32, 8>) -> !aud.sig<f32, 8> {
  // CHECK: %[[OUT:[a-zA-Z0-9_]+]] = memref.alloc() : memref<8xf32>
  // CHECK: scf.for
  // CHECK: memref.load %[[A]]
  // CHECK: memref.load %[[B]]
  // CHECK: arith.addf
  // CHECK: memref.store %{{.*}}, %[[OUT]]
  // CHECK: return %[[OUT]] : memref<8xf32>
  %y = aud.add %a, %b : !aud.sig<f32, 8>
  return %y : !aud.sig<f32, 8>
}

// CHECK-LABEL: func.func @add_dynamic
// CHECK-SAME: (%[[DA:[a-zA-Z0-9_]+]]: memref<?xf32>, %[[DB:[a-zA-Z0-9_]+]]: memref<?xf32>) -> memref<?xf32>
func.func @add_dynamic(%a: !aud.sig<f32, ?>, %b: !aud.sig<f32, ?>) -> !aud.sig<f32, ?> {
  // CHECK: %[[N:[a-zA-Z0-9_]+]] = memref.dim %[[DA]], %{{.*}} : memref<?xf32>
  // CHECK: memref.alloc(%[[N]]) : memref<?xf32>
  // CHECK: scf.for
  // CHECK: memref.load %[[DA]]
  // CHECK: memref.load %[[DB]]
  // CHECK: arith.addf
  %y = aud.add %a, %b : !aud.sig<f32, ?>
  return %y : !aud.sig<f32, ?>
}
