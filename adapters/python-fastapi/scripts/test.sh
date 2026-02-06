#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT_DIR"

if ! command -v python >/dev/null 2>&1; then
  echo "[python-fastapi test] python not found"
  exit 1
fi

if command -v pytest >/dev/null 2>&1; then
  echo "[python-fastapi test] pytest"
  pytest -q
  exit 0
fi

echo "[python-fastapi test] pytest not found; no tests run"
exit 0

