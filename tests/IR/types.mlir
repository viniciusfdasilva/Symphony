// Parse/print de !aud.sig com comprimento estático (N) e dinâmico (?).
// RUN: aud-opt %s | FileCheck %s
// RUN: aud-opt %s | aud-opt | FileCheck %s

// CHECK-LABEL: func.func @static_length
// CHECK-SAME: (%{{[a-zA-Z0-9_]+}}: !aud.sig<f32,{{ *}}4800>) -> !aud.sig<f32,{{ *}}4800>
// CHECK-NEXT: return %{{[a-zA-Z0-9_]+}} : !aud.sig<f32,{{ *}}4800>
func.func @static_length(%x: !aud.sig<f32, 4800>) -> !aud.sig<f32, 4800> {
  return %x : !aud.sig<f32, 4800>
}

// CHECK-LABEL: func.func @dynamic_length
// CHECK-SAME: (%{{[a-zA-Z0-9_]+}}: !aud.sig<f32,{{ *}}?>) -> !aud.sig<f32,{{ *}}?>
// CHECK-NEXT: return %{{[a-zA-Z0-9_]+}} : !aud.sig<f32,{{ *}}?>
func.func @dynamic_length(%x: !aud.sig<f32, ?>) -> !aud.sig<f32, ?> {
  return %x : !aud.sig<f32, ?>
}

// CHECK-LABEL: func.func @f64_element
// CHECK-SAME: !aud.sig<f64,{{ *}}128>
func.func @f64_element(%x: !aud.sig<f64, 128>) -> !aud.sig<f64, 128> {
  return %x : !aud.sig<f64, 128>
}
