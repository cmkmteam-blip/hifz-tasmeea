"""Split whole-surah MP3 files into one file per ayah (PLAN 11b).

Build-time tool, never shipped. Input:
  - a folder of surah files 001.mp3 .. 114.mp3: Saad Al-Ghamdi, Internet
    Archive item "Quran-MP3-Ghamdi", marked Public Domain;
  - QUD verse timestamps (saad_al_ghamdi_tarteel.zip, CC BY 4.0), measured on
    another encode of the same recording.

The two encodes are the same performance but not the same files: every
Internet Archive surah (except 1 and 9) starts with the same basmala clip,
and long surahs drift by a few seconds (small edits in one of them). So the
timestamps are not used as-is. For each surah the script:
  1. decodes the file in chunks tied to MP3 frame numbers, so the loudness
     timeline is exactly the timeline the cuts use (a whole-file decode adds
     time on damaged frames);
  2. finds where the first ayah starts (after the basmala clip) and from it
     the offset between the two timelines;
  3. tracks the offset pause by pause (Viterbi): each predicted pause moves
     to a real pause nearby, while a cost on change keeps the ayah lengths
     close to the timestamps (the short surahs are a separate take with
     small tempo differences);
  4. checks the result independently and refuses the surah otherwise:
     every ayah must be as long as the timestamps say (after the overall
     tempo ratio), and nearly every cut where the timestamps show a pause
     must sit in a real pause (ayahs recited joined have no pause to find);
  5. cuts at MP3 frame boundaries, without re-encoding: SSSAAA.mp3.

Usage:
  python split_by_ayah.py SURAH_DIR QUD_ZIP OUT_DIR [--surahs 1,2,112] [--dry-run]
"""

from __future__ import annotations

import argparse
import gzip
import json
import os
import sys
import tempfile
import zipfile
from pathlib import Path

import numpy as np
import soundfile as sf

HOP_S = 0.02  # loudness resolution
CHUNK_FRAMES = 5000  # frames decoded at a time
PREROLL_FRAMES = 20  # decoded before each chunk and dropped (bit reservoir)
BASE_S = 0.6  # local loudness average used for dips
HIT_WIN = 3  # windows (+-60 ms) around a predicted pause
DIP_CAP = 40.0  # one odd spot must not decide (dB)
DEEP_SHARE = 0.2  # a hit is a dip among the file's deepest 20%
REFINE_S = 0.15  # a cut may move this much to reach the quietest point
SHORT_S = 600.0  # shorter surahs: offsets tracked close to the anchor
SHORT_RANGE_S = 1.5  # short surahs: offsets within anchor +- this
TRACK_BELOW_S, TRACK_ABOVE_S = 2.0, 12.0  # long surahs: tracked range
DRIFT_COST = 1.0  # dip dB per HOP_S of offset change between pauses
# Checks (see _try):
LEN_REL_TOL = 0.25  # an ayah may differ by 25% of its expected length ...
LEN_ABS_TOL_S = 0.6  # ... or by this much, whichever is larger
MIN_IN_PAUSE = 0.8  # share of cuts at timestamp pauses that sit in a pause
NO_BASMALA = {1, 9}  # Al-Fatihah's basmala is its ayah 1; At-Tawbah has none

# --------------------------------------------------------------------------
# MP3 frames (MPEG 1/2/2.5 Layer III)

_BITRATES = {
    1: [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
    2: [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
}
_RATES = {3: [44100, 48000, 32000], 2: [22050, 24000, 16000], 0: [11025, 12000, 8000]}


def _id3v2_size(data: bytes) -> int:
    if data[:3] != b"ID3":
        return 0
    s = data[6:10]
    size = (s[0] << 21) | (s[1] << 14) | (s[2] << 7) | s[3]
    footer = 10 if data[5] & 0x10 else 0
    return 10 + size + footer


def mp3_frames(data: bytes):
    """(offset, length, start_seconds) of every audio frame, Xing/Info and
    ID3 tags excluded."""
    pos = _id3v2_size(data)
    end = len(data) - (128 if data[-128:-125] == b"TAG" else 0)
    t = 0.0
    out = []
    first = True
    while pos + 4 <= end:
        h = int.from_bytes(data[pos : pos + 4], "big")
        if (h >> 21) & 0x7FF != 0x7FF:
            pos += 1
            continue
        ver = (h >> 19) & 3  # 3 = MPEG1, 2 = MPEG2, 0 = MPEG2.5
        layer = (h >> 17) & 3  # 1 = Layer III
        br_i = (h >> 12) & 0xF
        sr_i = (h >> 10) & 3
        pad = (h >> 9) & 1
        if ver == 1 or layer != 1 or br_i in (0, 15) or sr_i == 3:
            pos += 1
            continue
        rate = _RATES[ver][sr_i]
        kbps = _BITRATES[1 if ver == 3 else 2][br_i]
        samples = 1152 if ver == 3 else 576
        length = (144 if ver == 3 else 72) * kbps * 1000 // rate + pad
        if length < 4 or pos + length > end:
            break
        frame = data[pos : pos + length]
        if first and (b"Xing" in frame[:64] or b"Info" in frame[:64]):
            first = False
            pos += length
            continue
        first = False
        out.append((pos, length, t))
        t += samples / rate
        pos += length
    return out


def cut(data: bytes, frames, start_s: float, end_s: float) -> bytes:
    return b"".join(data[o : o + n] for (o, n, t) in frames if start_s <= t < end_s)


# --------------------------------------------------------------------------
# Loudness on the frame timeline


def loudness(data: bytes, frames) -> np.ndarray:
    """dB per HOP_S window, indexed by frame time. Decoded CHUNK_FRAMES at a
    time (with PREROLL_FRAMES before each, dropped), so every sample sits at
    the time of the frame it came from."""
    if len(frames) < 2:
        return np.zeros(0)
    frame_s = frames[1][2] - frames[0][2]
    total = frames[-1][2] + frame_s
    pieces = []
    rate = None
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "chunk.mp3")
        for start in range(0, len(frames), CHUNK_FRAMES):
            stop = min(start + CHUNK_FRAMES, len(frames))
            lead = max(0, start - PREROLL_FRAMES)
            with open(path, "wb") as f:
                f.write(b"".join(data[o : o + n] for (o, n, _) in frames[lead:stop]))
            x, sr = sf.read(path, dtype="float32", always_2d=True)
            x = x.mean(axis=1)
            rate = sr
            want = (stop - start) * round(frame_s * sr)
            x = x[-want:] if len(x) >= want else np.pad(x, (want - len(x), 0))
            pieces.append(x)
    x = np.concatenate(pieces)
    hop = int(rate * HOP_S)
    n = len(x) // hop
    db = 10 * np.log10(np.mean(x[: n * hop].reshape(n, hop) ** 2, axis=1) + 1e-10)
    return db[: int(total / HOP_S) + 1]


def dip_depth(db: np.ndarray) -> np.ndarray:
    """How far each window sits below the loudness around it: the local
    average over +-BASE_S minus the lowest value within +-HIT_WIN windows."""
    w = int(BASE_S / HOP_S)
    kernel = np.ones(2 * w + 1) / (2 * w + 1)
    base = np.convolve(np.pad(db, w, mode="edge"), kernel, mode="valid")
    low = db.copy()
    for d in range(1, HIT_WIN + 1):
        low[d:] = np.minimum(low[d:], db[:-d])
        low[:-d] = np.minimum(low[:-d], db[d:])
    return np.minimum(base - low, DIP_CAP)


def first_ayah_onsets(db: np.ndarray) -> list[float]:
    """Candidate times where the first ayah starts after the basmala clip
    that opens each surah file: after every clear pause in 3.5-8.5 s, the
    first loud window. Several candidates, because a short first ayah has
    its own pause there too; the checks pick the right one."""
    a, b = int(3.5 / HOP_S), min(int(8.5 / HOP_S), len(db))
    if b - a < 10:
        return []
    smooth = np.convolve(db, np.ones(15) / 15, mode="same")
    floor, loud = np.percentile(db, 5), np.percentile(db, 90)
    quiet = floor + 0.3 * (loud - floor)
    speech = floor + 0.6 * (loud - floor)
    out = []
    i = a
    while i < b:
        if smooth[i] <= quiet:
            j = i
            while j < len(db) and db[j] < speech:
                j += 1
            if j < len(db) and j - i < int(2.0 / HOP_S):
                out.append(j * HOP_S)
            i = j + 1
        else:
            i += 1
    return out


# --------------------------------------------------------------------------
# Alignment


def pause_points(rows) -> np.ndarray:
    """Where the timestamps put the pauses: before the first ayah, between
    ayahs (middle of each gap) and after the last ayah."""
    pts = [rows[0][1] / 1000 - 0.15]
    pts += [(rows[i][2] + rows[i + 1][1]) / 2000 for i in range(len(rows) - 1)]
    pts.append(rows[-1][2] / 1000 + 0.2)
    return np.array(pts)


def _emission(points: np.ndarray, dips: np.ndarray, grid: np.ndarray):
    n = len(dips)
    idx = np.round(points / HOP_S).astype(int)[:, None] + grid[None, :]
    valid = (idx >= 0) & (idx < n)
    return np.where(valid, dips[np.clip(idx, 0, n - 1)], -50.0)


def constant_offset(points, dips, lo_s: float, hi_s: float) -> float:
    grid = np.arange(int(round(lo_s / HOP_S)), int(round(hi_s / HOP_S)) + 1)
    scores = _emission(points, dips, grid).mean(axis=0)
    return float(grid[int(np.argmax(scores))] * HOP_S)


def tracked_offsets(points, dips, lo_s: float, hi_s: float) -> np.ndarray:
    """An offset per pause: Viterbi over an offset grid maximizing the dips
    at the pauses minus DRIFT_COST per HOP_S of change between neighbours.
    The cost is high enough that one pause cannot move alone to a nearby
    dip; only slow drift and lasting jumps pay off."""
    grid = np.arange(int(round(lo_s / HOP_S)), int(round(hi_s / HOP_S)) + 1)
    e = _emission(points, dips, grid)
    m, k = e.shape
    v = e[0].copy()
    back = []
    for i in range(1, m):
        f = v.copy()
        arg = np.arange(k)
        for j in range(1, k):  # L1 distance transform, forward
            if f[j - 1] - DRIFT_COST > f[j]:
                f[j] = f[j - 1] - DRIFT_COST
                arg[j] = arg[j - 1]
        for j in range(k - 2, -1, -1):  # and backward
            if f[j + 1] - DRIFT_COST > f[j]:
                f[j] = f[j + 1] - DRIFT_COST
                arg[j] = arg[j + 1]
        back.append(arg)
        v = f + e[i]
    path = [int(np.argmax(v))]
    for arg in reversed(back):
        path.append(int(arg[path[-1]]))
    path.reverse()
    return grid[np.array(path)] * HOP_S


def quietest_near(db: np.ndarray, t_s: float) -> float:
    a = max(int((t_s - REFINE_S) / HOP_S), 0)
    b = min(int((t_s + REFINE_S) / HOP_S) + 1, len(db))
    if a >= b:
        return t_s
    return (a + int(np.argmin(db[a:b]))) * HOP_S


# --------------------------------------------------------------------------


def load_rows(qud_zip: Path):
    """Per surah: (ayah, start ms, end ms, silence after ms), canonical
    occurrences only (a repeated ayah inside the recitation is skipped)."""
    z = zipfile.ZipFile(qud_zip)
    v = json.loads(gzip.decompress(z.read("verse_timestamps.json.gz")))
    by_surah: dict[int, list] = {}
    for ref, start, end, canonical, silence in v["rows"]:
        if not canonical:
            continue
        s, a = (int(x) for x in ref.split(":"))
        by_surah.setdefault(s, []).append((a, start, end, silence))
    for s in by_surah:
        by_surah[s].sort()
    return by_surah


def _try(points, rows, db, dips, total, anchor):
    """Align with one anchor: (cut times, checks, passed)."""
    if total < SHORT_S:
        lo, hi = anchor - SHORT_RANGE_S, anchor + SHORT_RANGE_S
    else:
        lo, hi = anchor - TRACK_BELOW_S, anchor + TRACK_ABOVE_S
    offs = tracked_offsets(points, dips, lo, hi)
    where = np.array([quietest_near(db, p + o) for p, o in zip(points, offs)])

    # Check 1: every ayah as long as the timestamps say, after the tempo.
    ours, theirs = np.diff(where), np.diff(points)
    tempo = float(np.median(ours / theirs))
    want = theirs * tempo
    bad = [
        f"{rows[i][0]} ({ours[i]:.2f}s, expected {want[i]:.2f}s)"
        for i in range(len(ours))
        if abs(ours[i] - want[i]) > max(LEN_ABS_TOL_S, LEN_REL_TOL * want[i])
    ]
    # Check 2: cuts where the timestamps show a pause sit in a real pause.
    thr = float(np.percentile(dips, 100 * (1 - DEEP_SHARE)))
    paused = [i for i in range(1, len(points) - 1) if rows[i - 1][3] > 0]
    at = [min(int(where[i] / HOP_S), len(dips) - 1) for i in paused]
    in_pause = float(np.mean([dips[i] >= thr for i in at])) if at else 1.0
    checks = {
        "offset_first_s": round(float(offs[0]), 2),
        "offset_last_s": round(float(offs[-1]), 2),
        "tempo": round(tempo, 3),
        "in_pause": round(in_pause, 3),
        "length_mismatches": bad,
    }
    return where, checks, not bad and in_pause >= MIN_IN_PAUSE


def split_surah(path: Path, rows, out_dir: Path, surah: int, write: bool = True) -> dict:
    data = path.read_bytes()
    frames = mp3_frames(data)
    total = frames[-1][2] if frames else 0.0
    db = loudness(data, frames)
    dips = dip_depth(db)
    points = pause_points(rows)
    report = {"surah": surah, "ayahs": len(rows), "length_s": round(total, 1)}

    # Anchors: where the first ayah may start (after the basmala clip).
    if surah in NO_BASMALA:
        anchors = [constant_offset(points[:15], dips, -2.0, 10.0)]
    else:
        anchors = [t - rows[0][1] / 1000 for t in first_ayah_onsets(db)]
    if not anchors:
        report["error"] = "no basmala pause found; not cut"
        return report

    # Try each; prefer one that passes, then fewer length mismatches, then
    # more cuts in pauses.
    tried = []
    for anchor in anchors:
        where, checks, ok = _try(points, rows, db, dips, total, anchor)
        rank = (ok, -len(checks["length_mismatches"]), checks["in_pause"])
        tried.append((rank, anchor, where, checks, ok))
    _, anchor, where, checks, ok = max(tried, key=lambda t: t[0])
    report["anchor_s"] = round(anchor, 2)
    report.update(checks)
    if not ok:
        report["error"] = "checks failed; not cut"
        return report

    edges = [max(where[0], 0.0)] + list(where[1:-1]) + [min(where[-1], total + 1)]
    report["shortest_s"] = round(min(edges[i + 1] - edges[i] for i in range(len(rows))), 2)
    if not write:
        return report
    out_dir.mkdir(parents=True, exist_ok=True)
    # Al-Fatihah: the timestamps start at 1:2; 1:1 (the basmala) is what
    # comes before it in the file.
    if surah == 1 and rows[0][0] == 2:
        (out_dir / "001001.mp3").write_bytes(cut(data, frames, 0.0, edges[0]))
        report["ayahs"] += 1
    for i, row in enumerate(rows):
        ayah = row[0]
        piece = cut(data, frames, edges[i], edges[i + 1])
        (out_dir / f"{surah:03d}{ayah:03d}.mp3").write_bytes(piece)
    return report


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("surah_dir", type=Path)
    p.add_argument("qud_zip", type=Path)
    p.add_argument("out_dir", type=Path)
    p.add_argument("--surahs", default="")
    p.add_argument("--dry-run", action="store_true", help="check only, write nothing")
    args = p.parse_args()
    rows = load_rows(args.qud_zip)
    wanted = (
        [int(x) for x in args.surahs.split(",") if x]
        if args.surahs
        else list(range(1, 115))
    )
    reports = []
    for s in wanted:
        r = split_surah(args.surah_dir / f"{s:03d}.mp3", rows[s], args.out_dir, s, not args.dry_run)
        reports.append(r)
        print(json.dumps(r), flush=True)
    args.out_dir.mkdir(parents=True, exist_ok=True)
    (args.out_dir / "split_report.json").write_text(json.dumps(reports, indent=1))
    return 1 if any("error" in r for r in reports) else 0


if __name__ == "__main__":
    sys.exit(main())
