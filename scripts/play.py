#!/usr/bin/env python3
"""
Usage: scripts/play.py [--no-dealloc] <player> <input.mlir> [seconds] [output.wav]

Examples:
  scripts/play.py aplay examples/tone.mlir
  scripts/play.py mpv examples/tone.mlir 3 /tmp/test.wav
  scripts/play.py "ffplay -nodisp -autoexit" examples/tone.mlir
  scripts/play.py none examples/tone.mlir

Signal length:
  The length of a signal now lives in its type (!aud.sig<f32, N>), not in a
  pass option. To keep the [seconds] argument useful, every occurrence of the
  token __N__ in the .mlir is replaced by seconds * SAMPLE_RATE before
  compiling. Files without __N__ are compiled as they are, and their duration
  is whatever their types say.

Environment:
  SYMPHONY_ROOT   Project root (default: detected from this script)
  SYMPHONY_BUILD  Build directory (default: auto-detected)
  CXX             C++ compiler (default: clang++)
"""

import argparse
import ctypes
import ctypes.util
import os
import shlex
import shutil
import struct
import subprocess
import sys
import wave

from pathlib import Path

SAMPLE_RATE = 48000
LENGTH_TOKEN = "__N__"

# ---------------------------------------------------------
# Project paths (dynamic detection)
# ---------------------------------------------------------

ROOT = Path(
    os.environ.get(
        "SYMPHONY_ROOT",
        Path(__file__).resolve().parent.parent
    )
).resolve()

# Detect the build directory.
if os.environ.get("SYMPHONY_BUILD"):
    BUILD = Path(os.environ["SYMPHONY_BUILD"]).resolve()
    if not BUILD.is_absolute():
        BUILD = ROOT / BUILD
else:
    candidates = [
        ROOT / "build",
        ROOT / "build-llvm",
    ]

    BUILD = next(
        (
            directory
            for directory in candidates
            if (directory / "bin" / "aud-opt").is_file()
        ),
        ROOT / "build"
    )

AUD_OPT = BUILD / "bin" / "aud-opt"
LLVM_BIN = ROOT / ".local" / "llvm" / "bin"
WORK = BUILD / "play"

CXX = os.environ.get("CXX", "clang++")


# ---------------------------------------------------------
# MLIR MemRef descriptor
# ---------------------------------------------------------

class MemRef1D(ctypes.Structure):
    _fields_ = [
        ("allocated", ctypes.c_void_p),
        ("aligned", ctypes.c_void_p),
        ("offset", ctypes.c_int64),
        ("sizes", ctypes.c_int64 * 1),
        ("strides", ctypes.c_int64 * 1),
    ]


# ---------------------------------------------------------
# Utilities
# ---------------------------------------------------------

def run(cmd):
    cmd = [str(c) for c in cmd]
    subprocess.run(cmd, check=True)


def die(msg):
    print(msg, file=sys.stderr)
    sys.exit(1)


def find_llvm_tool(name):
    """
    Find an LLVM tool in the local LLVM installation
    or in PATH.
    """

    local_tool = LLVM_BIN / name

    if local_tool.is_file() and os.access(local_tool, os.X_OK):
        return local_tool

    from_path = shutil.which(name)

    if from_path:
        return Path(from_path)

    die(f"Missing LLVM tool: {name}")


# ---------------------------------------------------------
# Source preparation
# ---------------------------------------------------------

def prepare_source(mlir: Path, name: str, nsamples: int) -> Path:
    """
    Substitute __N__ by the number of samples. Returns the file to compile.
    """

    text = mlir.read_text()

    if LENGTH_TOKEN not in text:
        print(
            f"Note: {mlir.name} has no {LENGTH_TOKEN}; the duration argument "
            "is ignored and the length comes from the types in the file."
        )
        return mlir

    out = WORK / f"{name}.prepared.mlir"
    out.write_text(text.replace(LENGTH_TOKEN, str(nsamples)))

    return out


# ---------------------------------------------------------
# Compilation
# ---------------------------------------------------------

def compile_to_shared_lib(mlir: Path, name: str, dealloc: bool) -> Path:

    llvm_mlir = WORK / f"{name}.llvm.mlir"
    ll = WORK / f"{name}.ll"
    obj = WORK / f"{name}.o"
    so = WORK / f"{name}.so"

    mlir_translate = find_llvm_tool("mlir-translate")
    llc = find_llvm_tool("llc")

    print("==> Lowering (aud -> LLVM dialect)")

    passes = [f"--convert-aud-to-std=sample-rate={SAMPLE_RATE}"]

    if dealloc:
        # Frees the intermediate buffers (must run while still on memref).
        passes.append("--buffer-deallocation-pipeline")

    passes += [
        "--convert-scf-to-cf",
        "--convert-cf-to-llvm",
        "--convert-arith-to-llvm",
        "--convert-math-to-llvm",
        "--finalize-memref-to-llvm",
        "--convert-func-to-llvm",
        "--reconcile-unrealized-casts",
    ]

    run([AUD_OPT, mlir, *passes, "-o", llvm_mlir])

    print("==> LLVM IR and object file")

    run([
        mlir_translate,
        "--mlir-to-llvmir",
        llvm_mlir,
        "-o",
        ll,
    ])

    run([
        llc,
        "-O2",
        "-filetype=obj",
        "-relocation-model=pic",
        ll,
        "-o",
        obj,
    ])

    print("==> Building shared library")

    run([
        CXX,
        "-shared",
        "-O2",
        obj,
        "-o",
        so,
        "-lm",
    ])

    return so


# ---------------------------------------------------------
# Render audio
# ---------------------------------------------------------

def render(so: Path) -> list:
    """Call @fx through ctypes and return the samples."""

    lib = ctypes.CDLL(str(so))

    fx = lib._mlir_ciface_fx

    fx.argtypes = [ctypes.POINTER(MemRef1D)]
    fx.restype = None

    buf = MemRef1D()

    fx(ctypes.byref(buf))

    n = buf.sizes[0]

    if n <= 0:
        die("The MLIR function returned an empty buffer.")

    # aligned + offset (offset is in elements, not bytes)
    addr = (
        buf.aligned
        + buf.offset * ctypes.sizeof(ctypes.c_float)
    )

    samples = list(
        (ctypes.c_float * n).from_address(addr)
    )

    # Free the buffer allocated by the MLIR code.
    libc = ctypes.CDLL(ctypes.util.find_library("c"))

    libc.free.argtypes = [ctypes.c_void_p]
    libc.free.restype = None

    libc.free(buf.allocated)

    return samples


# ---------------------------------------------------------
# WAV output
# ---------------------------------------------------------

def write_wav(path: Path, samples: list):

    peak = max((abs(x) for x in samples), default=0.0)

    if peak > 1.0:
        print(
            f"Warning: peak {peak:.2f} > 1.0, the WAV will clip. "
            "Lower the gains in the .mlir."
        )

    pcm = struct.pack(
        f"<{len(samples)}h",
        *(
            int(max(-1.0, min(1.0, x)) * 32767.0)
            for x in samples
        ),
    )

    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(pcm)


# ---------------------------------------------------------
# Main
# ---------------------------------------------------------

def main():

    ap = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )

    ap.add_argument(
        "--no-dealloc",
        action="store_true",
        help="skip --buffer-deallocation-pipeline (intermediate buffers leak)",
    )

    ap.add_argument(
        "player",
        help='"aplay", "mpv", "ffplay -nodisp -autoexit" or "none"',
    )

    ap.add_argument(
        "input",
        type=Path,
        help=".mlir file",
    )

    ap.add_argument(
        "duration",
        nargs="?",
        type=float,
        default=1.0,
        help=f"duration in seconds, substituted into {LENGTH_TOKEN} (default: 1)",
    )

    ap.add_argument(
        "output",
        nargs="?",
        type=Path,
        help="output WAV file",
    )

    args = ap.parse_args()

    # Resolve input path.
    input_file = args.input.resolve()

    if not input_file.is_file():
        die(f"File not found: {input_file}")

    if args.duration <= 0:
        die("Duration must be greater than zero.")

    if not AUD_OPT.is_file() or not os.access(AUD_OPT, os.X_OK):
        die(
            f"Missing {AUD_OPT}.\n"
            "Build the project with:\n"
            f"  cmake --build {BUILD} --target aud-opt -j2"
        )

    WORK.mkdir(parents=True, exist_ok=True)

    name = input_file.stem

    wav = (
        args.output.resolve()
        if args.output
        else WORK / f"{name}.wav"
    )

    nsamples = int(SAMPLE_RATE * args.duration)

    print(f"Project root: {ROOT}")
    print(f"Build directory: {BUILD}")
    print(f"aud-opt: {AUD_OPT}")

    print(
        f"==> {name}: {args.duration}s, "
        f"{nsamples} samples at {SAMPLE_RATE} Hz"
    )

    if "llvm.emit_c_interface" not in input_file.read_text():
        print(
            f"Warning: {input_file} has no "
            "'llvm.emit_c_interface' on @fx; "
            "linking will likely fail.",
            file=sys.stderr,
        )

    source = prepare_source(input_file, name, nsamples)

    so = compile_to_shared_lib(
        source,
        name,
        dealloc=not args.no_dealloc,
    )

    print(f"==> Generating {wav}")

    samples = render(so)

    write_wav(wav, samples)

    print(
        f"Recorded {wav}: {len(samples)} samples"
    )

    if args.player == "none":
        print(f"==> Done (no playback): {wav}")
        return

    print(f"==> Playing with: {args.player}")

    run(
        shlex.split(args.player) + [wav]
    )


if __name__ == "__main__":

    try:
        main()

    except subprocess.CalledProcessError as e:
        die(
            f"Command failed ({e.returncode}): "
            f"{' '.join(map(str, e.cmd))}"
        )
