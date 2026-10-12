"""Run candidates on the leakage-free Quranic ASR benchmark (600 clips) and score them
with the benchmark's own score.py (dev-only; audio and models are git-ignored).

Usage: python bench_eval.py <engine> [limit]
  tilawa   Tilawa v0.2.0 FastConformer full-mixed ONNX (raw 16 kHz input, greedy CTC)
  muno     Muno459/fastconformer-quran q8 ONNX (80-dim log-mel from model_config.yaml,
           greedy CTC, SentencePiece tokenizer.model)
Writes bench/hyps_<engine>.jsonl.
"""

import json
import os
import subprocess
import sys
import time

import librosa
import numpy as np
import onnxruntime as ort
import sentencepiece as spm
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
BENCH = os.path.join(HERE, "bench")
CAND = os.path.join(ROOT, "tools", "asr_candidates")
BLANK = 1024


def load16k(path):
    x, sr = sf.read(path, dtype="float32", always_2d=True)
    x = x.mean(axis=1)
    if sr != 16000:
        x = librosa.resample(x, orig_sr=sr, target_sr=16000)
    return x.astype(np.float32)


def ctc_greedy(ids):
    out, prev = [], -1
    for i in ids:
        if i != prev and i != BLANK:
            out.append(int(i))
        prev = i
    return out


class Tilawa:
    def __init__(self):
        d = os.path.join(CAND, "tilawa-fastconformer")
        opts = ort.SessionOptions()
        opts.intra_op_num_threads = 4
        self.sess = ort.InferenceSession(os.path.join(d, "fastconformer_full_mixed.onnx"), opts, providers=["CPUExecutionProvider"])
        vocab = json.load(open(os.path.join(d, "vocab.json"), encoding="utf-8"))
        self.pieces = {int(k): v for k, v in vocab.items()}

    def __call__(self, x):
        lp = self.sess.run(None, {"audio_signal": x[None, :], "length": np.array([len(x)], np.int64)})[0][0]
        ids = ctc_greedy(lp.argmax(-1))
        return "".join(self.pieces[i] for i in ids).replace("▁", " ").strip()


class Muno:
    """NeMo AudioToMelSpectrogramPreprocessor settings from model_config.yaml:
    16 kHz, 25 ms hann window, 10 ms hop, n_fft 512, 80 mels (slaney), power 2,
    log(x + 2^-24), per-feature normalisation over time; dither off at inference."""

    def __init__(self):
        d = os.path.join(CAND, "muno459")
        opts = ort.SessionOptions()
        opts.intra_op_num_threads = 4
        self.sess = ort.InferenceSession(os.path.join(d, "onnx", "model.q8.onnx"), opts, providers=["CPUExecutionProvider"])
        self.sp = spm.SentencePieceProcessor(model_file=os.path.join(d, "tokenizer.model"))
        self.mel = librosa.filters.mel(sr=16000, n_fft=512, n_mels=80, fmin=0, fmax=8000, norm="slaney", htk=False)

    def features(self, x):
        x = np.concatenate([x[:1], x[1:] - 0.97 * x[:-1]])  # pre-emphasis
        spec = librosa.stft(x, n_fft=512, win_length=400, hop_length=160, window="hann", center=True, pad_mode="constant")
        power = np.abs(spec) ** 2
        mel = np.log(self.mel @ power + 2 ** -24)
        mu = mel.mean(axis=1, keepdims=True)
        sd = mel.std(axis=1, keepdims=True)
        return ((mel - mu) / (sd + 1e-5)).astype(np.float32)

    def __call__(self, x):
        f = self.features(x)[None]
        lp = self.sess.run(None, {"audio_signal": f, "length": np.array([f.shape[2]], np.int64)})[0][0]
        ids = ctc_greedy(lp.argmax(-1))
        return self.sp.decode(ids).strip()


class MunoSherpa:
    """Same model through sherpa-onnx, which computes the 80-dim features itself
    from the metadata added to the ONNX (PLAN 11.4 option 1)."""

    def __init__(self):
        import sherpa_onnx

        d = os.path.join(CAND, "muno459", "sherpa")
        self.rec = sherpa_onnx.OfflineRecognizer.from_nemo_ctc(
            model=os.path.join(d, "model.q8.sherpa.onnx"),
            tokens=os.path.join(d, "tokens.txt"),
            num_threads=4,
            sample_rate=16000,
            feature_dim=80,
            decoding_method="greedy_search",
        )

    def __call__(self, x):
        s = self.rec.create_stream()
        s.accept_waveform(16000, x)
        self.rec.decode_stream(s)
        text = s.result.text.strip()
        del s  # sherpa streams are native; without this the run slowed and stalled
        return text


ENGINES = {"tilawa": Tilawa, "muno": Muno, "muno_sherpa": MunoSherpa}


def main(argv):
    name = argv[0]
    limit = int(argv[1]) if len(argv) > 1 else None
    rows = [json.loads(l) for l in open(os.path.join(BENCH, "benchmark.jsonl"), encoding="utf-8") if l.strip()]
    if limit:
        rows = rows[:limit]
    model = ENGINES[name]()
    out_path = os.path.join(BENCH, f"hyps_{name}.jsonl")
    t0 = time.perf_counter()
    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        for i, r in enumerate(rows, 1):
            try:
                hyp = model(load16k(os.path.join(BENCH, r["audio"])))
            except Exception as e:
                hyp = ""
                print(f"{r['id']}: FAILED {e}", flush=True)
            f.write(json.dumps({"id": r["id"], "text": hyp}, ensure_ascii=False) + "\n")
            f.flush()
            if i % 50 == 0:
                print(f"{i}/{len(rows)} {time.perf_counter() - t0:.0f}s", flush=True)
    print(f"done {len(rows)} clips in {time.perf_counter() - t0:.0f}s -> {out_path}", flush=True)
    subprocess.run([sys.executable, os.path.join(BENCH, "score.py"), "--hyps", out_path, "--manifest", os.path.join(BENCH, "benchmark.jsonl")], check=False)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
