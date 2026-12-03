<img width="1983" height="793" alt="28f87e8f-071f-472a-adb7-ce29ee4f1561" src="https://github.com/user-attachments/assets/f117df88-18f5-425d-98a4-fb1963289dd2" />


# Symphony
An MLIR dialect for audio effects and synthesizers.

# aud-mlir

An out-of-tree [MLIR](https://mlir.llvm.org) dialect for audio effects and
synthesizers.

`aud` lets you describe an audio processing graph (oscillators, filters,
delays, envelopes, mixers).

> **Status:** early stage / experimental. The dialect is under design;
> syntax and operation names may change.

## Playlist on YouTube

[take a look](https://www.youtube.com/playlist?list=PLZXF2-PR36ak)

## Operations:
Actually `Symphony` provides two operations: 
* `aud.osc` :  Define a signal by its frequency (e.g., 440 Hz, note A).
* `aud.gain`:  Control the signal amplitude. Its formula is: $y(t) = G \cdot x(t)$
* `aud.add` :  Sums two audio signals sample by sample, mixing them into one.
## Example (illustrative syntax)

```mlir
func.func @main() -> !aud.sig<f32, 48000> attributes {llvm.emit_c_interface} {
  %t = func.call @fx() : () -> !aud.sig<f32, 48000>
  return %t : !aud.sig<f32, 48000>
}

func.func @fx() -> !aud.sig<f32, 48000> attributes {llvm.emit_c_interface} {
  %a = aud.osc {shape = #aud.wave<sine>, freq = 440.0  : f32, duty = 0.25 : f32} : !aud.sig<f32, 48000>  
  %b = aud.osc {shape = #aud.wave<sine>, freq = 554.36 : f32, duty = 0.25 : f32} : !aud.sig<f32, 48000>
  %x = aud.add %a, %b : !aud.sig<f32, 48000>
  %o = aud.gain %x {db = -6.0 : f32} : !aud.sig<f32, 48000>
  return %o : !aud.sig<f32, 48000>
}
```

## MLIR - Nokia Tune 

```mlir
// Nokia Tune (Gran Vals) - 13 notes, 146400 samples = 3.05 s at 48000 Hz.
func.func @fx() -> !aud.sig<f32, 146400> attributes {llvm.emit_c_interface} {
  %n0  = aud.osc {freq = 1318.51 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // E6
  %n1  = aud.osc {freq = 1174.66 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // D6
  %n2  = aud.osc {freq = 739.99  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>  // F#5
  %n3  = aud.osc {freq = 830.61  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>  // G#5
  %n4  = aud.osc {freq = 1108.73 : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // C#6
  %n5  = aud.osc {freq = 987.77  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // B5
  %n6  = aud.osc {freq = 587.33  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>  // D5
  %n7  = aud.osc {freq = 659.26  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>  // E5
  %n8  = aud.osc {freq = 987.77  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // B5
  %n9  = aud.osc {freq = 880.00  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 6000>   // A5
  %n10 = aud.osc {freq = 554.37  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>  // C#5
  %n11 = aud.osc {freq = 659.26  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 12000>  // E5
  %n12 = aud.osc {freq = 880.00  : f32, shape = #aud.wave<triangle>} : !aud.sig<f32, 38400>  // A5

  %out = aud.concat %n0, %n1, %n2, %n3, %n4, %n5, %n6, %n7, %n8, %n9, %n10, %n11, %n12
    : !aud.sig<f32, 6000>, !aud.sig<f32, 6000>, !aud.sig<f32, 12000>, !aud.sig<f32, 12000>,
      !aud.sig<f32, 6000>, !aud.sig<f32, 6000>, !aud.sig<f32, 12000>, !aud.sig<f32, 12000>,
      !aud.sig<f32, 6000>, !aud.sig<f32, 6000>, !aud.sig<f32, 12000>, !aud.sig<f32, 12000>,
      !aud.sig<f32, 38400> -> !aud.sig<f32, 146400>

  return %out : !aud.sig<f32, 146400>
}
```

## Get Started:

Requires Linux (or WSL2), `cmake` (≥ 3.20), `ninja`, `clang`, `lld`, `ccache`, `git` and `python3`.

```bash
git clone --recurse-submodules https://github.com/viniciusfdasilva/Symphony.git
cd Symphony

./scripts/build-llvm.sh
./scripts/build-symphony.sh
```

## Run:
> WANT TO HEAR WHAT YOU PROGRAMMED?

##### Symphony provides a script to play what you've programmed.

```bash
./build/bin/aud-opt examples/chord.mlir
./scripts/play.py <player> examples/chord.mlir
```

`play.sh` usage: `<player> <input.mlir> [seconds] [output.wav]`. Use `none` as the player to only generate the WAV.


## Related work

- [DSP-MLIR](https://github.com/tridhapuku/DSP_MLIR): a general-purpose DSP
  dialect and DSL for MLIR, used here as a design reference
- [Faust](https://faust.grame.fr): functional language for audio DSP
