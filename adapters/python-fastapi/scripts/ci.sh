#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT_DIR"

bash adapters/python-fastapi/scripts/lint.sh
bash adapters/python-fastapi/scripts/test.sh

echo "[python-fastapi ci] OK"

