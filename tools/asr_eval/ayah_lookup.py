"""Turn Saboorhsn phoneme output into Arabic by ayah lookup (dev-only).

For each hypothesis, find the ayah whose phoneme string (ordered_quran_phonemes.json,
`aya_phoneme`) has the smallest Levenshtein distance, searching all 6236 ayahs,
then output that ayah's Uthmani text. Scored with score.py on the same clips.

This is retrieval, not character conversion: it is only valid if the app knows the
ayah being recited. The result shows whether the model's phonemes identify the ayah.
"""

import json
import os
import sys

from rapidfuzz.distance import Levenshtein
from rapidfuzz.process import extractOne

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
sys.path.insert(0, HERE)
from score import cer, wer  # noqa: E402


def main():
    idx = json.load(open(os.path.join(ROOT, "tools", "asr_candidates", "quran-stt-onnx", "ordered_quran_phonemes.json"), encoding="utf-8"))
    keys = list(idx)
    phon = [idx[k]["aya_phoneme"] for k in keys]
    manifest = [json.loads(l) for l in open(os.path.join(HERE, "manifest.jsonl"), encoding="utf-8") if l.strip()]
    hyps = {r["id"]: r["text"] for r in map(json.loads, open(os.path.join(HERE, "hyps_saboorhsn.jsonl"), encoding="utf-8"))}
    rows = []
    for m in manifest:
        hyp_ph = hyps[m["id"]]
        best, dist, i = extractOne(hyp_ph, phon, scorer=Levenshtein.distance)
        key = keys[i]
        text = idx[key]["aya_text"]
        rows.append({"id": m["id"], "text": text, "key": key, "phoneme_distance": dist})
        ref_key = m["id"].replace("_", ":")
        print(f"{m['id']}: ref {ref_key} -> found {key} {'OK' if key == ref_key else 'WRONG'} | phoneme dist {dist} | CER {cer(m['text'], text):.3f} WER {wer(m['text'], text):.3f}")
    with open(os.path.join(HERE, "hyps_saboorhsn_ayah.jsonl"), "w", encoding="utf-8", newline="\n") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    from score import score
    print("overall:", json.dumps(score(manifest, rows), ensure_ascii=False))
    print("ayah identified correctly:", sum(1 for m, r in zip(manifest, rows) if m["id"].replace("_", ":") == r["key"]), "of", len(manifest))


if __name__ == "__main__":
    sys.exit(main())
