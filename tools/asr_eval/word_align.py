"""Word-by-word check of Saboorhsn phoneme output against a known ayah (dev-only).

The app knows which ayah the student is reciting, so the expected words are known.
The raw output (no word spaces) is cut into one consecutive piece per expected word,
choosing cuts that minimise the phoneme edit distance to each word's phonemes
(`aya_phonemes_list` in ordered_quran_phonemes.json). A word is "ok" when its piece is
close to its phonemes, "wrong" when it is not, and "missing" when its piece is empty.

Controls: the same check on hypotheses with one word deleted and one word replaced,
to see whether those errors are reported on the right words.
"""

import json
import os
import sys

from rapidfuzz.distance import Levenshtein

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
sys.path.insert(0, HERE)
from score import cer, score, wer  # noqa: E402

TOLERANCE = 0.3  # max phoneme edit distance / word phoneme length for "ok"


def load_index():
    return json.load(open(os.path.join(ROOT, "tools", "asr_candidates", "quran-stt-onnx", "ordered_quran_phonemes.json"), encoding="utf-8"))


def align(hyp, phon_words):
    """Cut hyp into len(phon_words) consecutive pieces minimising total edit distance.
    Returns a list of (piece, distance) per word."""
    n, m = len(hyp), len(phon_words)
    INF = float("inf")
    best = [[INF] * (n + 1) for _ in range(m + 1)]
    back = [[0] * (n + 1) for _ in range(m + 1)]
    best[0][0] = 0
    for j in range(1, m + 1):
        p = phon_words[j - 1]
        for i in range(n + 1):
            for k in range(i + 1):
                if best[j - 1][k] == INF:
                    continue
                c = best[j - 1][k] + Levenshtein.distance(hyp[k:i], p)
                if c < best[j][i]:
                    best[j][i] = c
                    back[j][i] = k
    end = min(range(n + 1), key=lambda i: best[m][i])
    cuts = [end]
    for j in range(m, 0, -1):
        cuts.append(back[j][cuts[-1]])
    cuts.reverse()  # cuts[j] = start of word j (0-based), cuts[m] = end
    out = []
    for j in range(m):
        piece = hyp[cuts[j]:cuts[j + 1]]
        out.append((piece, Levenshtein.distance(piece, phon_words[j])))
    return out


def aligned(entry):
    """True when the model's phoneme chunks map one-to-one to the Arabic words."""
    return len(entry["aya_text"].split()) == len(entry["aya_phonemes_list"])


def check_ayah(hyp, entry):
    words = entry["aya_text"].split()
    phon = entry["aya_phonemes_list"]
    if len(words) != len(phon):
        raise ValueError("word and phoneme counts differ; use aligned() first")
    result = []
    for w, p, (piece, d) in zip(words, phon, align(hyp, phon)):
        if piece == "":
            status = "missing"
        elif d <= max(1, round(TOLERANCE * len(p))):
            status = "ok"
        else:
            status = "wrong"
        result.append({"word": w, "phon": p, "piece": piece, "dist": d, "status": status})
    return result


def rebuilt_text(result):
    """Output Arabic text: ok words as written in the ayah, wrong/missing words dropped."""
    return " ".join(r["word"] for r in result if r["status"] == "ok")


def main():
    idx = load_index()
    manifest = [json.loads(l) for l in open(os.path.join(HERE, "manifest.jsonl"), encoding="utf-8") if l.strip()]
    hyps = {r["id"]: r["text"] for r in map(json.loads, open(os.path.join(HERE, "hyps_saboorhsn.jsonl"), encoding="utf-8"))}
    rows = []
    skipped = []
    print("== real clips (known ayah, word by word)")
    for m in manifest:
        key = m["id"].replace("_", ":")
        entry = idx[key]
        if not aligned(entry):
            skipped.append(m)
            print(f"{m['id']}: UNALIGNED ({len(entry['aya_text'].split())} words, {len(entry['aya_phonemes_list'])} phoneme chunks) - not scored word by word")
            continue
        res = check_ayah(hyps[m["id"]], entry)
        text = rebuilt_text(res)
        rows.append({"id": m["id"], "text": text})
        counts = {s: sum(1 for r in res if r["status"] == s) for s in ("ok", "wrong", "missing")}
        print(f"{m['id']} ({len(res)} words): {counts}")
        for r in res:
            if r["status"] != "ok":
                print(f"   {r['status']}: {r['word']} | dist {r['dist']} | piece '{r['piece']}' vs '{r['phon']}'")
        print(f"   CER {cer(m['text'], text):.3f}  WER {wer(m['text'], text):.3f}")
    scored = [m for m in manifest if m not in skipped]
    print("overall (aligned clips only):", json.dumps(score(scored, rows), ensure_ascii=False))
    with open(os.path.join(HERE, "hyps_saboorhsn_words.jsonl"), "w", encoding="utf-8", newline="\n") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    print("\n== controls on 2:3 (synthetic errors in the raw output)")
    entry = idx["2:3"]
    assert aligned(entry)
    base = hyps["2_3"]
    phon = entry["aya_phonemes_list"]
    # Control hypotheses built from the expected word phonemes with one edit each.
    cases = {
        "word 4 deleted": "".join(phon[:3] + phon[4:]),
        "word 6 replaced by word 2": "".join(phon[:5]) + phon[1] + "".join(phon[6:]),
        "no error (true phonemes)": "".join(phon),
    }
    for label, hyp in cases.items():
        res = check_ayah(hyp, entry)
        flagged = [r["word"] for r in res if r["status"] != "ok"]
        print(f"{label}: flagged {len(flagged)} -> {flagged}")
    print("(real output for reference, flagged words listed above)")


if __name__ == "__main__":
    sys.exit(main())
