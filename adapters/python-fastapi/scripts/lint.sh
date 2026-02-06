#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT_DIR"

if ! command -v python >/dev/null 2>&1; then
  echo "[python-fastapi lint] python not found"
  exit 1
fi

if command -v ruff >/dev/null 2>&1; then
  echo "[python-fastapi lint] ruff check ."
  ruff check .
  exit 0
fi

echo "[python-fastapi lint] ruff not found; fallback: python -m compileall"
python -m compileall .

