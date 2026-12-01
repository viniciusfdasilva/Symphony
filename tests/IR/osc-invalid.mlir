// Erros do verificador de aud.osc.
// RUN: aud-opt %s -split-input-file -verify-diagnostics

func.func @zero_freq() -> !aud.sig<f32, 8> {
  // expected-error@+1 {{frequency must be positive}}
  %a = aud.osc {shape = #aud.wave<sine>, freq = 0.0 : f32} : !aud.sig<f32, 8>
  return %a : !aud.sig<f32, 8>
}

// -----

func.func @negative_freq() -> !aud.sig<f32, 8> {
  // expected-error@+1 {{frequency must be positive}}
  %a = aud.osc {shape = #aud.wave<sine>, freq = -440.0 : f32} : !aud.sig<f32, 8>
  return %a : !aud.sig<f32, 8>
}

// -----

func.func @dynamic_length() -> !aud.sig<f32, ?> {
  // expected-error@+1 {{result type must have a static length}}
  %a = aud.osc {shape = #aud.wave<sine>, freq = 440.0 : f32} : !aud.sig<f32, ?>
  return %a : !aud.sig<f32, ?>
}

// -----

func.func @duty_too_large() -> !aud.sig<f32, 8> {
  // expected-error@+1 {{duty must be in}}
  %a = aud.osc {shape = #aud.wave<pulse>, freq = 440.0 : f32, duty = 1.5 : f32} : !aud.sig<f32, 8>
  return %a : !aud.sig<f32, 8>
}

// -----

func.func @duty_negative() -> !aud.sig<f32, 8> {
  // expected-error@+1 {{duty must be in}}
  %a = aud.osc {shape = #aud.wave<pulse>, freq = 440.0 : f32, duty = -0.5 : f32} : !aud.sig<f32, 8>
  return %a : !aud.sig<f32, 8>
}
