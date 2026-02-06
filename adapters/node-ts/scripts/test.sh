#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f "package.json" ]]; then
  echo "[node-ts test] missing package.json (is this a Node repo?)"
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "[node-ts test] npm not found"
  exit 1
fi

echo "[node-ts test] npm test --silent"
if npm test --silent; then
  exit 0
fi

echo "[node-ts test] fallback: npm run test -- --silent"
npm run -s test -- --silent

