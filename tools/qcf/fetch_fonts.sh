#!/bin/bash
# Downloads the 604 King Fahd (QCF V2) page fonts into assets/qcf/fonts and
# converts them to TTF. Run once before a release build (NOTES.md, 2026-11-02).
set -e
cd "$(dirname "$0")/../.."
mkdir -p assets/qcf/fonts
for n in $(seq 1 604); do
  [ -s "assets/qcf/fonts/p$n.ttf" ] || [ -s "assets/qcf/fonts/p$n.woff" ] ||
    curl -s --retry 3 -o "assets/qcf/fonts/p$n.woff" \
      "https://static.qurancdn.com/fonts/quran/hafs/v2/woff/p$n.woff"
done
python tools/qcf/woff_to_ttf.py
bash tools/qcf/fetch_surah_header.sh
