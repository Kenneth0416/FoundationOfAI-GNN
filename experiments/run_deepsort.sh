#!/usr/bin/env bash
set -euo pipefail
# Runs DeepSORT on MOT17-02 and MOT17-04 using official detections.

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DATA_ROOT=${DATA_ROOT:-${ROOT_DIR}/data/mot17/MOT17/train}
OUTPUT_ROOT=${OUTPUT_ROOT:-${ROOT_DIR}/experiments/results}
TRACKER_NAME=${TRACKER_NAME:-deepsort}
OUTPUT_DIR=${OUTPUT_DIR:-${OUTPUT_ROOT}/${TRACKER_NAME}/data}
REPO_DIR=${REPO_DIR:-${ROOT_DIR}/external/deep_sort_pytorch}
SEQUENCES=(MOT17-02 MOT17-04)

mkdir -p "${OUTPUT_DIR}" "${ROOT_DIR}/experiments/logs"

if [ ! -d "${REPO_DIR}" ]; then
  git clone https://github.com/ZQPei/deep_sort_pytorch "${REPO_DIR}"
fi

pushd "${REPO_DIR}" > /dev/null
pip install -r requirements.txt

for seq in "${SEQUENCES[@]}"; do
  seq_path="${DATA_ROOT}/${seq}"
  if [ ! -f "${seq_path}/det/det.txt" ]; then
    echo "Detection file missing for ${seq}" >&2
    exit 1
  fi
  python tools/demo.py \
    --dataset MOT17 \
    --input-video "${seq_path}/img1" \
    --detection-file "${seq_path}/det/det.txt" \
    --output "${OUTPUT_DIR}/${seq}.txt" \
    --save_dir "${OUTPUT_DIR}/${seq}" \
    --display False || true
  echo "Finished ${seq}" | tee -a "${ROOT_DIR}/experiments/logs/deepsort_run.log"
done
popd > /dev/null
