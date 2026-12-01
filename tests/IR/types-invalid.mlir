// Verificação do tipo !aud.sig.

// RUN: aud-opt %s -split-input-file -verify-diagnostics

// -----

func.func @zero_length(%x: !aud.sig<f32, 0>) { return }
// expected-error@-1 {{length must be positive or '?', got 0}}

// -----

func.func @int_element(%x: !aud.sig<i32, 8>) { return }
// expected-error@-1 {{element type must be a float type, got 'i32'}}
