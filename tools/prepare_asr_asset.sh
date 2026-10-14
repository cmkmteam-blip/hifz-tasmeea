#!/usr/bin/env bash
# Copies the recitation model into the on-demand model asset pack before a build.
#
# The model is NOT committed to git (NPL-1.1 file, 132 MB). Keep it at
#   tools/asr_candidates/muno459/sherpa/model.q8.sherpa.onnx
# (git-ignored). This script copies it to the model pack
#   android/model_pack/src/main/assets/asr/model.q8.onnx
# (git-ignored) and checks its SHA-256. Run it before `flutter build appbundle`.
# Google Play delivers the pack on demand (PLAN 11.3); the app never bundles it.
#
# Usage (from the repository root, in Git Bash):
#   bash tools/prepare_asr_asset.sh
set -euo pipefail

SRC="tools/asr_candidates/muno459/sherpa/model.q8.sherpa.onnx"
DST="android/model_pack/src/main/assets/asr/model.q8.onnx"
# Must match asrModelSha256 in lib/tasmee/asr_model.dart.
EXPECTED="87d25ba57f35192c55aaf5e7c15362afefc5f72dd74f0bf5088810e4190f3288"

if [ ! -f "$SRC" ]; then
  echo "Model not found: $SRC" >&2
  echo "Put model.q8.sherpa.onnx there (see NOTES.md, M9 build step)." >&2
  exit 1
fi

mkdir -p "$(dirname "$DST")"
cp "$SRC" "$DST"

ACTUAL="$(sha256sum "$DST" | cut -c1-64)"
if [ "$ACTUAL" != "$EXPECTED" ]; then
  rm -f "$DST"
  echo "SHA-256 mismatch for $SRC; removed the copy. Expected $EXPECTED, got $ACTUAL." >&2
  exit 1
fi

echo "OK: $DST ($(stat -c%s "$DST") bytes), SHA-256 matches."
