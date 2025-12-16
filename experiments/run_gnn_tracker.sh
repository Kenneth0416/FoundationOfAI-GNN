#!/usr/bin/env bash
set -euo pipefail
# Runs the mot_neural_solver GNN-based tracker on MOT17-02 and MOT17-04 using official detections.

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DATA_ROOT=${DATA_ROOT:-${ROOT_DIR}/data/mot17/MOT17/train}
OUTPUT_ROOT=${OUTPUT_ROOT:-${ROOT_DIR}/experiments/results}
TRACKER_NAME=${TRACKER_NAME:-gnn}
OUTPUT_DIR=${OUTPUT_DIR:-${OUTPUT_ROOT}/${TRACKER_NAME}/data}
REPO_DIR=${REPO_DIR:-${ROOT_DIR}/external/mot_neural_solver}
CONFIG=${CONFIG:-configs/eval_mot17.yml}
SEQUENCES=(MOT17-02 MOT17-04)

mkdir -p "${OUTPUT_DIR}" "${ROOT_DIR}/experiments/logs"

if [ ! -d "${REPO_DIR}" ]; then
  git clone https://github.com/dvl-tum/mot_neural_solver "${REPO_DIR}"
fi

pushd "${REPO_DIR}" > /dev/null
pip install -r requirements.txt
python -m pip install -e .

for seq in "${SEQUENCES[@]}"; do
  seq_path="${DATA_ROOT}/${seq}"
  if [ ! -f "${seq_path}/det/det.txt" ]; then
    echo "Detection file missing for ${seq}" >&2
    exit 1
  fi
  python scripts/run_mot_challenge.py \
    --config ${CONFIG} \
    --seq_name ${seq} \
    --data_dir "${DATA_ROOT}" \
    --output_dir "${OUTPUT_DIR}" || true
  echo "Finished ${seq}" | tee -a "${ROOT_DIR}/experiments/logs/gnn_run.log"
done
popd > /dev/null
