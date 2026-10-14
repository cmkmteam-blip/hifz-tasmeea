"""Re-encode the per-ayah MP3 files into the compact Opus set the app bundles
(PLAN 11b). Build-time tool, never shipped as a tool.

Input: a folder of SSSAAA.mp3 files (from split_by_ayah.py).
Output: OUT_DIR/SSSAAA.opus (mono, 16 kHz, Opus in Ogg) and OUT_DIR/index.json
listing the ayahs present, plus the settings used. For the app, OUT_DIR is
android/audio_pack/src/main/assets/ghamdi (git-ignored; PLAN 11.3).

Opus is much better than MP3 at the same bitrate for speech. Level 0.97 in
libsndfile gives about 14 kbps with a waveform SNR of about 11.6 dB against
the 16 kHz source (measured on 002:255); the total is about 155 MB for all
6,236 ayahs. Higher levels sound better and cost more space (0.95: ~20 kbps).

Usage: python encode_bundle.py AYAH_DIR OUT_DIR [--level 0.97]
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

import numpy as np
import soundfile as sf
from soundfile import _ffi, _snd

RATE = 16000
DEFAULT_LEVEL = 0.97
NAME = re.compile(r"^(\d{3})(\d{3})\.mp3$")


def encode(samples: np.ndarray, level: float) -> bytes:
    import io

    buf = io.BytesIO()
    f = sf.SoundFile(buf, "w", samplerate=RATE, channels=1, format="OGG", subtype="OPUS")
    _snd.sf_command(
        f._file, _snd.SFC_SET_COMPRESSION_LEVEL, _ffi.new("double *", level), _ffi.sizeof("double")
    )
    f.write(samples)
    f.close()
    return buf.getvalue()


def to_16k_mono(path: Path) -> np.ndarray:
    x, sr = sf.read(str(path), dtype="float32", always_2d=True)
    m = x.mean(axis=1)
    if sr == RATE:
        return m
    n = int(round(len(m) * RATE / sr))
    t = np.linspace(0, len(m) - 1, n)
    return np.interp(t, np.arange(len(m)), m).astype("float32")


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("ayah_dir", type=Path)
    p.add_argument("out_dir", type=Path)
    p.add_argument("--level", type=float, default=DEFAULT_LEVEL)
    args = p.parse_args()
    args.out_dir.mkdir(parents=True, exist_ok=True)
    present: dict[str, list[int]] = {}
    total = 0
    files = sorted(f for f in args.ayah_dir.glob("*.mp3") if NAME.match(f.name))
    for i, f in enumerate(files, 1):
        s, a = (int(x) for x in NAME.match(f.name).groups())
        data = encode(to_16k_mono(f), args.level)
        (args.out_dir / f"{s:03d}{a:03d}.opus").write_bytes(data)
        total += len(data)
        present.setdefault(f"{s:03d}", []).append(a)
        if i % 500 == 0:
            print(f"{i}/{len(files)}", flush=True)
    index = {
        "codec": "opus",
        "rate": RATE,
        "channels": 1,
        "level": args.level,
        "ayahs": present,
    }
    (args.out_dir / "index.json").write_text(
        json.dumps(index, separators=(",", ":")), encoding="utf-8"
    )
    print(json.dumps({"files": len(files), "bytes": total, "mb": round(total / 1e6, 1)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
