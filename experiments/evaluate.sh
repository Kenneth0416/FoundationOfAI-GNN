#!/usr/bin/env bash
set -euo pipefail
# Evaluates DeepSORT and GNN tracker outputs using trackeval (HOTA + IDS).

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DATA_ROOT=${DATA_ROOT:-${ROOT_DIR}/data/mot17/MOT17/train}
PRED_ROOT=${PRED_ROOT:-${ROOT_DIR}/experiments/results}
EVAL_DIR=${EVAL_DIR:-${ROOT_DIR}/experiments/evaluation}
SEQUENCES=(MOT17-02 MOT17-04)

mkdir -p "${EVAL_DIR}"

python - <<'PYCODE'
import json
from pathlib import Path

root = Path('${ROOT_DIR}')
data_root = Path('${DATA_ROOT}')
pred_root = Path('${PRED_ROOT}')
seqs = ${SEQUENCES!r}

config = {
    'USE_PARALLEL': False,
    'PRINT_RESULTS': True,
    'TRACKERS_TO_EVAL': ['deepsort', 'gnn'],
    'SEQ_TO_EVAL': seqs,
    'METRICS': ['HOTA', 'CLEAR'],
    'GT_FOLDER': str(data_root),
    'TRACKERS_FOLDER': str(pred_root),
    'TRACKER_SUB_FOLDER': 'data',
    'OUTPUT_FOLDER': str(Path('${EVAL_DIR}') / 'trackeval_output'),
}
config_path = Path('${EVAL_DIR}') / 'trackeval_config.json'
config_path.write_text(json.dumps(config, indent=2))
print('Wrote evaluation config to', config_path)
PYCODE

python -m trackeval --config "${EVAL_DIR}/trackeval_config.json" 2>&1 | tee "${EVAL_DIR}/trackeval.log" || true

python - <<'PYCODE'
import csv
import re
from pathlib import Path

eval_dir = Path('${EVAL_DIR}')
out_csv = Path('${ROOT_DIR}') / 'experiments/results/metrics.csv'
summary_root = eval_dir / 'trackeval_output'
trackers = ['deepsort', 'gnn']

def extract_metrics(summary_files):
    metrics = {}
    pattern = re.compile(r'^(HOTA|IDSW):\s*([0-9.]+)')
    for path in summary_files:
        for line in path.read_text().splitlines():
            match = pattern.match(line.strip())
            if match:
                key, val = match.group(1), match.group(2)
                metrics[key] = val
        if metrics:
            break
    return metrics

rows = [('Method', 'IDS', 'HOTA')]
for tracker in trackers:
    summaries = list(summary_root.glob(f'**/{tracker}/*summary*.txt'))
    metrics = extract_metrics(summaries)
    rows.append((tracker, metrics.get('IDSW', 'pending'), metrics.get('HOTA', 'pending')))

with out_csv.open('w', newline='') as f:
    writer = csv.writer(f)
    writer.writerows(rows)
print('Wrote metrics table to', out_csv)
PYCODE
