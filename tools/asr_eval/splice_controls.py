"""Mistake controls for the Tilawa FastConformer on real audio (dev-only).

Uses the model's own CTC frame timings (80 ms per frame) on clip 2_4 to
(1) cut one word out of the audio (a skipped word) and
(2) replace one word's audio with another word from the same clip (a wrong word),
then decodes the edited audio and aligns it word by word with the reference.
"""

import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
sys.path.insert(0, HERE)
from compare_candidates import TilawaFastConformer  # noqa: E402
from run_eval import load16k  # noqa: E402
from score import normalize  # noqa: E402

FRAME = 1280  # samples per output frame: 8x subsampling of 10 ms hops at 16 kHz
LEAD, TAIL = int(0.25 * 16000), int(0.5 * 16000)


def pad(x):
    return np.concatenate([np.zeros(LEAD, np.float32), x, np.zeros(TAIL, np.float32)])


def word_spans(model, x):
    """Return [(word, start_sample, end_sample)] in the padded signal."""
    lp = model.sess.run(None, {"audio_signal": x[None, :], "length": np.array([len(x)], np.int64)})[0][0]
    ids = lp.argmax(-1)
    words, prev = [], -1
    for f, i in enumerate(ids):
        if i != prev and i != model.blank:
            piece = model.pieces[int(i)]
            if piece.startswith("▁") or not words:
                words.append([piece.lstrip("▁"), f, f])
            else:
                words[-1][0] += piece
            words[-1][2] = f
        prev = i
    return [(w, s * FRAME, (e + 1) * FRAME) for w, s, e in words]


def align(ref_words, hyp_words):
    """Levenshtein word alignment -> list of (op, ref, hyp)."""
    n, m = len(ref_words), len(hyp_words)
    d = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(n + 1):
        d[i][0] = i
    for j in range(m + 1):
        d[0][j] = j
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            d[i][j] = min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (ref_words[i - 1] != hyp_words[j - 1]))
    ops, i, j = [], n, m
    while i or j:
        if i and j and d[i][j] == d[i - 1][j - 1] + (ref_words[i - 1] != hyp_words[j - 1]):
            ops.append(("ok" if ref_words[i - 1] == hyp_words[j - 1] else "wrong", ref_words[i - 1], hyp_words[j - 1]))
            i, j = i - 1, j - 1
        elif i and d[i][j] == d[i - 1][j] + 1:
            ops.append(("missing", ref_words[i - 1], ""))
            i -= 1
        else:
            ops.append(("added", "", hyp_words[j - 1]))
            j -= 1
    return ops[::-1]


def report(label, model, x, ref):
    hyp = model(x)
    ops = align(normalize(ref).split(), normalize(hyp).split())
    flagged = [(o, r, h) for o, r, h in ops if o != "ok"]
    print(f"{label}: {hyp}")
    print(f"   flagged: {flagged if flagged else 'none'}")


def main():
    model = TilawaFastConformer()
    manifest = {r["id"]: r for r in map(json.loads, open(os.path.join(HERE, "manifest.jsonl"), encoding="utf-8"))}
    ref = manifest["2_4"]["text"]
    x = pad(load16k(os.path.join(ROOT, manifest["2_4"]["audio"])))
    spans = word_spans(model, x)
    print("word spans (s):", [(w, round(s / 16000, 2), round(e / 16000, 2)) for w, s, e in spans])
    report("original", model, x, ref)

    # (1) skip word 5 (إليك): cut from its first frame to the next word's first frame.
    k = 4
    cut = np.concatenate([x[: spans[k][1]], x[spans[k + 1][1]:]])
    report(f"word {k + 1} cut out ({spans[k][0]})", model, cut, ref)

    # (2) wrong word: replace word 9 (قبلك) with the audio of word 5 (إليك).
    a, b = 8, 4
    seg = x[spans[b][1]: spans[b + 1][1]]
    swap = np.concatenate([x[: spans[a][1]], seg, x[spans[a + 1][1]:]])
    report(f"word {a + 1} ({spans[a][0]}) replaced by word {b + 1} ({spans[b][0]})", model, swap, ref)


if __name__ == "__main__":
    sys.exit(main())
