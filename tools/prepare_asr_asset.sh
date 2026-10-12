#!/usr/bin/env bash
# Copies the recitation model into the app's asset folder before a build.
#
# The model is NOT committed to git (NPL-1.1 file, 132 MB). Keep it at
#   tools/asr_candidates/muno459/sherpa/model.q8.sherpa.onnx
# (git-ignored). This script copies it to assets/asr/model.q8.onnx (also
# git-ignored) and checks its SHA-256. Run it before `flutter build apk`.
#
# Usage (from the repository root, in Git Bash):
#   bash tools/prepare_asr_asset.sh
set -euo pipefail

SRC="tools/asr_candidates/muno459/sherpa/model.q8.sherpa.onnx"
DST="assets/asr/model.q8.onnx"
# Must match asrModelSha256 in lib/tasmee/asr_model.dart.
EXPECTED="87d25ba57f35192c55aaf5e7c15362afefc5f72dd74f0bf5088810e4190f3288"

if [ ! -f "$SRC" ]; then
  echo "Model not found: $SRC" >&2
  echo "Put model.q8.sherpa.onnx there (see NOTES.md, M9 build step)." >&2
  exit 1
fi

mkdir -p assets/asr
cp "$SRC" "$DST"

ACTUAL="$(sha256sum "$DST" | cut -c1-64)"
if [ "$ACTUAL" != "$EXPECTED" ]; then
  rm -f "$DST"
  echo "SHA-256 mismatch for $SRC; removed the copy. Expected $EXPECTED, got $ACTUAL." >&2
  exit 1
fi

echo "OK: $DST ($(stat -c%s "$DST") bytes), SHA-256 matches."
