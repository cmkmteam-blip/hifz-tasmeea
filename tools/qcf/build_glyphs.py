"""Builds assets/qcf/glyphs.txt from the quran.com v4 page data (QCF V2).

One line per ayah, in mushaf order (6236 lines). Each line lists the ayah's
words in order, the end-of-ayah marker last, as "<page>:<glyphs>" tokens
separated by spaces: the glyphs are drawn with the font of that page
(assets/qcf/fonts/p<page>.woff).

Usage: python tools/qcf/build_glyphs.py <folder with 1.json .. 604.json>
"""
import json
import sys
from pathlib import Path

src = Path(sys.argv[1])
verses = {}
order = []
for page in range(1, 605):
    data = json.loads((src / f"{page}.json").read_text(encoding="utf-8"))
    for v in data["verses"]:
        key = v["id"]
        if key not in verses:
            verses[key] = {}
            order.append(key)
        for w in v["words"]:
            # A word that opens a hizb quarter is two glyphs (the ۞ sign and
            # the word); they stay one token with a no-break space between.
            code = w["code_v2"].replace(" ", " ")
            verses[key][w["position"]] = (w["page_number"], code, w["char_type_name"])

order.sort()
assert len(order) == 6236, len(order)
out = []
for key in order:
    words = [verses[key][p] for p in sorted(verses[key])]
    assert words[-1][2] == "end", key
    out.append(" ".join(f"{pg}:{code}" for pg, code, _ in words))
dest = Path(__file__).resolve().parents[2] / "assets" / "qcf" / "glyphs.txt"
dest.write_text("\n".join(out) + "\n", encoding="utf-8")
print("ayahs", len(out), "words", sum(len(l.split(" ")) for l in out))
