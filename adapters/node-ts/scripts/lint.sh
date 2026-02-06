#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f "package.json" ]]; then
  echo "[node-ts lint] missing package.json (is this a Node repo?)"
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "[node-ts lint] npm not found"
  exit 1
fi

echo "[node-ts lint] npm run lint"
npm run -s lint

