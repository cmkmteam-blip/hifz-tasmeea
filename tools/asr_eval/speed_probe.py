"""Runtime-fit and CPU speed probe for ASR candidates (PLAN 11.4 / 11.7).

Measures load time, decode time and model size on a SYNTHETIC 6 s clip
(seeded noise). It says nothing about accuracy: CER/WER needs labelled Quran
audio (see NOTES.md, M9 model selection). Dev-only; never shipped.
"""

import json
import os
import sys
import time

import numpy as np
import sherpa_onnx

ROOT = os.path.join(os.path.dirname(__file__), "..", "asr_candidates")


def size_mb(paths):
    return sum(os.path.getsize(p) for p in paths) / 1e6


def clip(seconds=6.0, rate=16000):
    rng = np.random.default_rng(7)
    return rng.normal(0, 0.05, int(seconds * rate)).astype(np.float32), rate


def probe(name, build, files, runs=3):
    t0 = time.perf_counter()
    rec = build()
    load = time.perf_counter() - t0
    samples, rate = clip()
    times = []
    text = ""
    for _ in range(runs):
        s = rec.create_stream()
        s.accept_waveform(rate, samples)
        t = time.perf_counter()
        rec.decode_stream(s)
        times.append(time.perf_counter() - t)
        text = s.result.text
    row = {
        "model": name,
        "size_mb": round(size_mb(files), 1),
        "load_s": round(load, 2),
        "decode_s_per_6s": round(min(times), 3),
        "output_chars_on_noise": len(text),
    }
    print(json.dumps(row, ensure_ascii=False))
    return row


def probe_online(name, build, files, runs=3):
    t0 = time.perf_counter()
    rec = build()
    load = time.perf_counter() - t0
    samples, rate = clip()
    times = []
    text = ""
    for _ in range(runs):
        s = rec.create_stream()
        s.accept_waveform(rate, samples)
        s.input_finished()
        t = time.perf_counter()
        while rec.is_ready(s):
            rec.decode_stream(s)
        times.append(time.perf_counter() - t)
        text = rec.get_result(s)
    row = {
        "model": name,
        "size_mb": round(size_mb(files), 1),
        "load_s": round(load, 2),
        "decode_s_per_6s": round(min(times), 3),
        "output_chars_on_noise": len(text),
    }
    print(json.dumps(row, ensure_ascii=False))
    return row


def main():
    rows = []
    syn = os.path.join(ROOT, "synthesium-transducer")
    syn_files = [os.path.join(syn, f) for f in ("encoder.int8.onnx", "decoder.int8.onnx", "joiner.int8.onnx")]
    rows.append(
        probe(
            "synthesium-fastconformer-transducer-int8",
            lambda: sherpa_onnx.OfflineRecognizer.from_transducer(
                encoder=syn_files[0],
                decoder=syn_files[1],
                joiner=syn_files[2],
                tokens=os.path.join(syn, "tokens.txt"),
                num_threads=4,
                sample_rate=16000,
                feature_dim=80,
                decoding_method="greedy_search",
                model_type="nemo_transducer",
            ),
            syn_files,
        )
    )
    sab = os.path.join(ROOT, "quran-stt-onnx")
    sab_model = os.path.join(sab, "quran-stt-int8.onnx")
    # Streaming zipformer CTC: the graph has a fixed 61-frame chunk, so the
    # offline recognizer rejects a 6 s clip. Use the online recognizer.
    rows.append(
        probe_online(
            "saboorhsn-zipformer-ctc-int8",
            lambda: sherpa_onnx.OnlineRecognizer.from_zipformer2_ctc(
                model=sab_model,
                tokens=os.path.join(sab, "tokens.txt"),
                num_threads=4,
                sample_rate=16000,
                feature_dim=80,
                decoding_method="greedy_search",
            ),
            [sab_model],
        )
    )
    with open(os.path.join(os.path.dirname(__file__), "speed_probe.json"), "w", encoding="utf-8") as f:
        json.dump(rows, f, ensure_ascii=False, indent=2)


if __name__ == "__main__":
    sys.exit(main())
