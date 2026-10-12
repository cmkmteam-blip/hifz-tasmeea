"""Compare text-output candidates on tools/asr_eval/manifest.jsonl (dev-only).

Engines:
  tilawa-fc   Tilawa v0.2.0 fastconformer_full_mixed.onnx (NVIDIA base, CTC branch,
              preprocessing inside the graph, int4/int8) via onnxruntime, greedy CTC.
  mohammed    mohammed/fastconformer-quran-ar-onnx-int8 (Quran fine-tune, transducer)
              via sherpa-onnx offline nemo_transducer.
  synthesium  Synthesium transducer (NVIDIA base, RNNT branch, int8) via sherpa-onnx.

Prints per-file CER/WER (score.py, PLAN 11.6) and mean decode time; writes
hyps_<engine>.jsonl (git-ignored).
"""

import json
import os
import sys
import time

import numpy as np
import onnxruntime as ort
import sherpa_onnx

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
CAND = os.path.join(ROOT, "tools", "asr_candidates")
sys.path.insert(0, HERE)
from run_eval import load16k  # noqa: E402
from score import cer, score, wer  # noqa: E402


class TilawaFastConformer:
    def __init__(self):
        d = os.path.join(CAND, "tilawa-fastconformer")
        opts = ort.SessionOptions()
        opts.intra_op_num_threads = 4
        self.sess = ort.InferenceSession(
            os.path.join(d, "fastconformer_full_mixed.onnx"), opts, providers=["CPUExecutionProvider"]
        )
        vocab = json.load(open(os.path.join(d, "vocab.json"), encoding="utf-8"))
        self.pieces = {int(k): v for k, v in vocab.items()}
        self.blank = 1024

    def __call__(self, samples):
        x = samples.astype(np.float32)[None, :]
        n = np.array([x.shape[1]], dtype=np.int64)
        lp = self.sess.run(None, {"audio_signal": x, "length": n})[0][0]
        ids = lp.argmax(axis=-1)
        out, prev = [], -1
        for i in ids:
            if i != prev and i != self.blank:
                out.append(self.pieces.get(int(i), ""))
            prev = i
        return "".join(out).replace("▁", " ").strip()


class SherpaTransducer:
    def __init__(self, folder, encoder, decoder, joiner):
        d = os.path.join(CAND, folder)
        self.rec = sherpa_onnx.OfflineRecognizer.from_transducer(
            encoder=os.path.join(d, encoder),
            decoder=os.path.join(d, decoder),
            joiner=os.path.join(d, joiner),
            tokens=os.path.join(d, "tokens.txt"),
            num_threads=4,
            sample_rate=16000,
            feature_dim=80,
            decoding_method="greedy_search",
            model_type="nemo_transducer",
        )

    def __call__(self, samples):
        s = self.rec.create_stream()
        s.accept_waveform(16000, samples)
        self.rec.decode_stream(s)
        return s.result.text


ENGINES = {
    "tilawa-fc": lambda: TilawaFastConformer(),
    "mohammed": lambda: SherpaTransducer("mohammed-fc-int8", "encoder.int8.onnx", "decoder.int8.onnx", "joiner.int8.onnx"),
    "synthesium": lambda: SherpaTransducer("synthesium-transducer", "encoder.int8.onnx", "decoder.int8.onnx", "joiner.int8.onnx"),
}


def main(argv):
    names = argv or list(ENGINES)
    manifest = [json.loads(l) for l in open(os.path.join(HERE, "manifest.jsonl"), encoding="utf-8") if l.strip()]
    clips = [(r["id"], load16k(os.path.join(ROOT, r["audio"])), r["text"]) for r in manifest]
    for name in names:
        try:
            t0 = time.perf_counter()
            run = ENGINES[name]()
            load = time.perf_counter() - t0
        except Exception as e:  # report and continue with the next engine
            print(f"\n== {name}: FAILED TO LOAD: {e}")
            continue
        rows = []
        print(f"\n== {name} (load {load:.2f} s)")
        for cid, samples, ref in clips:
            t = time.perf_counter()
            try:
                hyp = run(samples)
            except Exception as e:
                hyp = ""
                print(f"{cid}: FAILED: {e}")
            ms = round((time.perf_counter() - t) * 1000)
            rows.append({"id": cid, "text": hyp, "ms": ms})
            print(f"{cid}: CER {cer(ref, hyp):.3f} WER {wer(ref, hyp):.3f} {ms} ms | {hyp}")
        with open(os.path.join(HERE, f"hyps_{name}.jsonl"), "w", encoding="utf-8", newline="\n") as f:
            for r in rows:
                f.write(json.dumps(r, ensure_ascii=False) + "\n")
        print("overall:", json.dumps(score(manifest, rows), ensure_ascii=False),
              "| mean ms:", round(sum(r["ms"] for r in rows) / len(rows)))


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
