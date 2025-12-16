#!/usr/bin/env bash
set -euo pipefail
# Downloads the MOT17 dataset sequences MOT17-02 and MOT17-04 with official detections.
# The script keeps everything under data/mot17.

DATA_ROOT=${DATA_ROOT:-data/mot17}
SEQUENCES=(MOT17-02 MOT17-04)
BASE_URL=https://motchallenge.net/data/MOT17.zip

mkdir -p "${DATA_ROOT}"
cd "${DATA_ROOT}"

if [ ! -f MOT17.zip ]; then
  echo "Downloading MOT17 archive (may be large)..."
  wget --progress=dot:giga "${BASE_URL}" -O MOT17.zip
fi

if [ ! -d MOT17 ]; then
  echo "Extracting MOT17 archive..."
  unzip -q MOT17.zip
fi

for seq in "${SEQUENCES[@]}"; do
  if [ ! -d "MOT17/train/${seq}" ]; then
    echo "Sequence ${seq} not found after extraction." >&2
    exit 1
  fi
  echo "Prepared ${seq}"
done

echo "Official detections assumed under MOT17/train/<SEQ>/det/det.txt"
