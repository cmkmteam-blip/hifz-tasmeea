"""CER / WER for Quran recitation hypotheses (PLAN 11.6 normalization).

Usage:
  python score.py --manifest manifest.jsonl --hyps hyps.jsonl

manifest.jsonl rows: {"id", "text"} (reference text, Uthmani or imlaei).
hyps.jsonl rows:     {"id", "text"} (model output).
Dev-only; never shipped.
"""

import argparse
import json
import re
import sys

# Combining marks (harakat, sukun, shadda, Quranic small letters): Mn category.
_DIACRITIC = re.compile(
    "[ؐ-ًؚ-ٰٟۖ-ۭ࣓-ࣿﹰ-ﹿ]"
)
_TATWEEL = "ـ"
# ZWNJ (U+200C) separates words in the project text; other zero-width marks are dropped.
_ZW = re.compile("[​‍‎‏‪-‮⁦-⁩﻿]")
_UNIFY = str.maketrans(
    {
        "أ": "ا",  # أ -> ا
        "إ": "ا",  # إ -> ا
        "آ": "ا",  # آ -> ا
        "ٱ": "ا",  # ٱ (wasla) -> ا
        "ٲ": "ا",
        "ٳ": "ا",
        "ٵ": "ا",
        "ا": "ا",
        "ؤ": "و",  # ؤ -> و
        "ئ": "ي",  # ئ -> ي
        "ى": "ي",  # ى -> ي
        "ة": "ه",  # ة -> ه
    }
)


def normalize(text: str) -> str:
    t = _ZW.sub("", text).replace("‌", " ")
    # Superscript alef is a letter in Uthmani (مَٰلِك = مالك), not a diacritic.
    t = t.replace("ٰ", "ا")
    t = _DIACRITIC.sub("", t).replace(_TATWEEL, "")
    t = t.translate(_UNIFY)
    t = re.sub(r"[^\w\s]", " ", t)  # punctuation, Quranic ornaments
    return " ".join(t.split())


def _edits(ref, hyp) -> int:
    prev = list(range(len(hyp) + 1))
    for i, r in enumerate(ref, 1):
        cur = [i]
        for j, h in enumerate(hyp, 1):
            cur.append(min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (r != h)))
        prev = cur
    return prev[-1]


def cer(ref: str, hyp: str) -> float:
    r = normalize(ref).replace(" ", "")
    h = normalize(hyp).replace(" ", "")
    return _edits(r, h) / max(1, len(r))


def wer(ref: str, hyp: str) -> float:
    r = normalize(ref).split()
    h = normalize(hyp).split()
    return _edits(r, h) / max(1, len(r))


def score(manifest_rows, hyp_rows):
    hyps = {row["id"]: row["text"] for row in hyp_rows}
    missing = []
    c_err = c_len = w_err = w_len = 0.0
    for row in manifest_rows:
        if row["id"] not in hyps:
            missing.append(row["id"])
            continue
        ref, hyp = row["text"], hyps[row["id"]]
        rn = normalize(ref).replace(" ", "")
        hn = normalize(hyp).replace(" ", "")
        c_err += _edits(rn, hn)
        c_len += len(rn)
        rw, hw = normalize(ref).split(), normalize(hyp).split()
        w_err += _edits(rw, hw)
        w_len += len(rw)
    return {
        "clips": len(manifest_rows) - len(missing),
        "missing": missing,
        "cer": round(c_err / max(1, c_len), 4),
        "wer": round(w_err / max(1, w_len), 4),
    }


def main(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument("--manifest", required=True)
    p.add_argument("--hyps", required=True)
    a = p.parse_args(argv)
    with open(a.manifest, encoding="utf-8") as f:
        manifest = [json.loads(line) for line in f if line.strip()]
    with open(a.hyps, encoding="utf-8") as f:
        hyps = [json.loads(line) for line in f if line.strip()]
    print(json.dumps(score(manifest, hyps), ensure_ascii=False, indent=2))


if __name__ == "__main__":
    sys.exit(main())
