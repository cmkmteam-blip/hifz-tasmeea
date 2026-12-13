#!/bin/bash
# Puts the King Fahd surah banner font (QCF_SurahHeader) at
# assets/qcf/surah_header.ttf. It has no public redistribution licence, so it
# is not in git (THIRD_PARTY_NOTICES.md). Keep your own copy somewhere private
# and set SURAH_HEADER_FONT_URL to it; CI reads it from a repository variable.
set -e
cd "$(dirname "$0")/../.."
OUT=assets/qcf/surah_header.ttf
SHA=de261a309bdd42262e1a268d5ead56b6ea8366cd59124baedea3903561d7370b
if [ -s "$OUT" ] && echo "$SHA  $OUT" | sha256sum -c --quiet - 2>/dev/null; then
  exit 0
fi
if [ -z "$SURAH_HEADER_FONT_URL" ]; then
  echo "Missing $OUT. Get the QCF_SurahHeader font (Quranic Universal Library," >&2
  echo "https://qul.tarteel.ai) and put it there, or set SURAH_HEADER_FONT_URL." >&2
  exit 1
fi
curl -sfL --retry 3 -o "$OUT" "$SURAH_HEADER_FONT_URL"
echo "$SHA  $OUT" | sha256sum -c --quiet -
