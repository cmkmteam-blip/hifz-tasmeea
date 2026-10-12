"""Run Synthesium (transducer, int8) and Saboorhsn (zipformer CTC, int8) on
tools/asr_eval/manifest.jsonl and score them with score.py (PLAN 11.6).

Writes hyps_<model>.jsonl, prints per-file and overall CER/WER and decode
time per clip. Dev-only; never shipped. Audio is resampled to 16 kHz mono.
"""

import json
import os
import sys
import time

import numpy as np
import sherpa_onnx
import soundfile as sf
from scipy.signal import resample_poly

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
CAND = os.path.join(ROOT, "tools", "asr_candidates")
sys.path.insert(0, HERE)
from score import cer, score, wer  # noqa: E402


def load16k(path):
    x, sr = sf.read(path, dtype="float32", always_2d=True)
    x = x.mean(axis=1)
    if sr != 16000:
        from math import gcd

        g = gcd(sr, 16000)
        x = resample_poly(x, 16000 // g, sr // g).astype(np.float32)
    return x


def make_synthesium():
    d = os.path.join(CAND, "synthesium-transducer")
    return sherpa_onnx.OfflineRecognizer.from_transducer(
        encoder=os.path.join(d, "encoder.int8.onnx"),
        decoder=os.path.join(d, "decoder.int8.onnx"),
        joiner=os.path.join(d, "joiner.int8.onnx"),
        tokens=os.path.join(d, "tokens.txt"),
        num_threads=4,
        sample_rate=16000,
        feature_dim=80,
        decoding_method="greedy_search",
        model_type="nemo_transducer",
    ), "offline"


def make_saboorhsn():
    d = os.path.join(CAND, "quran-stt-onnx")
    return sherpa_onnx.OnlineRecognizer.from_zipformer2_ctc(
        model=os.path.join(d, "quran-stt-int8.onnx"),
        tokens=os.path.join(d, "tokens.txt"),
        num_threads=4,
        sample_rate=16000,
        feature_dim=80,
        decoding_method="greedy_search",
    ), "online"


def transcribe(rec, kind, samples):
    s = rec.create_stream()
    s.accept_waveform(16000, samples)
    t = time.perf_counter()
    if kind == "offline":
        rec.decode_stream(s)
        text = s.result.text
    else:
        s.input_finished()
        while rec.is_ready(s):
            rec.decode_stream(s)
        text = rec.get_result(s)
    return text, time.perf_counter() - t


def main():
    manifest = [json.loads(l) for l in open(os.path.join(HERE, "manifest.jsonl"), encoding="utf-8") if l.strip()]
    clips = [(r["id"], load16k(os.path.join(ROOT, r["audio"])), r["text"]) for r in manifest]
    for name, make in (("synthesium", make_synthesium), ("saboorhsn", make_saboorhsn)):
        rec, kind = make()
        rows = []
        times = []
        for cid, samples, ref in clips:
            text, dt = transcribe(rec, kind, samples)
            times.append(dt)
            rows.append({"id": cid, "text": text, "ms": round(dt * 1000)})
        with open(os.path.join(HERE, f"hyps_{name}.jsonl"), "w", encoding="utf-8", newline="\n") as f:
            for r in rows:
                f.write(json.dumps(r, ensure_ascii=False) + "\n")
        print(f"\n== {name}")
        for cid, samples, ref in clips:
            hyp = next(r["text"] for r in rows if r["id"] == cid)
            ms = next(r["ms"] for r in rows if r["id"] == cid)
            print(f"{cid}: CER {cer(ref, hyp):.3f} WER {wer(ref, hyp):.3f} {ms} ms | hyp: {hyp}")
        overall = score(manifest, rows)
        print("overall:", json.dumps(overall, ensure_ascii=False))
        print(f"decode ms per clip (mean): {round(1000 * sum(times) / len(times))}")


if __name__ == "__main__":
    sys.exit(main())
