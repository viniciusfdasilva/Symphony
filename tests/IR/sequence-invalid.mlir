// Erros dos verificadores de aud.silence, aud.env e aud.concat.
// RUN: aud-opt %s -split-input-file -verify-diagnostics

func.func @silence_dynamic() -> !aud.sig<f32, ?> {
  // expected-error@+1 {{result type must have a static length}}
  %s = aud.silence : !aud.sig<f32, ?>
  return %s : !aud.sig<f32, ?>
}

// -----

func.func @env_negative_attack(%x: !aud.sig<f32, 8>) -> !aud.sig<f32, 8> {
  // expected-error@+1 {{attack must be non-negative}}
  %e = aud.env %x, -0.01, 0.02 : !aud.sig<f32, 8>
  return %e : !aud.sig<f32, 8>
}

// -----

func.func @env_negative_release(%x: !aud.sig<f32, 8>) -> !aud.sig<f32, 8> {
  // expected-error@+1 {{release must be non-negative}}
  %e = aud.env %x, 0.01, -0.02 : !aud.sig<f32, 8>
  return %e : !aud.sig<f32, 8>
}

// -----

func.func @concat_wrong_sum(%a: !aud.sig<f32, 4>, %b: !aud.sig<f32, 8>) -> !aud.sig<f32, 13> {
  // expected-error@+1 {{result length must be 12}}
  %c = aud.concat %a, %b : !aud.sig<f32, 4>, !aud.sig<f32, 8> -> !aud.sig<f32, 13>
  return %c : !aud.sig<f32, 13>
}

// -----

func.func @concat_dynamic_needs_dynamic_result(%a: !aud.sig<f32, ?>, %b: !aud.sig<f32, 8>) -> !aud.sig<f32, 8> {
  // expected-error@+1 {{result length must be '?'}}
  %c = aud.concat %a, %b : !aud.sig<f32, ?>, !aud.sig<f32, 8> -> !aud.sig<f32, 8>
  return %c : !aud.sig<f32, 8>
}

// -----

func.func @concat_element_mismatch(%a: !aud.sig<f32, 4>, %b: !aud.sig<f64, 8>) -> !aud.sig<f32, 12> {
  // expected-error@+1 {{same element type}}
  %c = aud.concat %a, %b : !aud.sig<f32, 4>, !aud.sig<f64, 8> -> !aud.sig<f32, 12>
  return %c : !aud.sig<f32, 12>
}
