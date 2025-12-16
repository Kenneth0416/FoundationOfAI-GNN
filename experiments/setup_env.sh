#!/usr/bin/env bash
set -euo pipefail
# Lightweight environment setup for reproducible validation
# Creates a local virtual environment under .venv and installs required packages.

PYTHON_BIN=${PYTHON_BIN:-python3}
VENV_DIR=${VENV_DIR:-.venv}

${PYTHON_BIN} -m venv "${VENV_DIR}"
source "${VENV_DIR}/bin/activate"

pip install --upgrade pip
pip install torch numpy scipy opencv-python motmetrics tqdm trackeval

python --version
pip freeze | sed 's/^/- /'
