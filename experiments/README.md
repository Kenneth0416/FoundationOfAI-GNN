# Lightweight MOT17 validation pipeline

This folder contains reproducible scripts for running a lightweight experimental validation under identical detection conditions. The goal is to compare DeepSORT against the GNN-based `mot_neural_solver` on MOT17 sequences 02 and 04 using official detections.

## Usage
1. **Environment**: `./experiments/setup_env.sh`
2. **Data**: `./experiments/download_mot17.sh`
3. **DeepSORT**: `./experiments/run_deepsort.sh`
4. **GNN tracker**: `./experiments/run_gnn_tracker.sh`
5. **Evaluation (IDS + HOTA)**: `./experiments/evaluate.sh`

Results are expected under `experiments/results/` with tracker outputs in MOTChallenge format (one tracker per subfolder, sequence TXT files inside `data/`) and evaluation summaries in `experiments/evaluation/`. Running `evaluate.sh` writes `experiments/results/metrics.csv` automatically when summaries are present.

> Note: The scripts default to CPU-friendly settings and use the official MOT detections without any retraining or hyperparameter tuning.
