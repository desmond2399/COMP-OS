#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT_DIR"

bash adapters/node-ts/scripts/lint.sh
bash adapters/node-ts/scripts/test.sh

echo "[node-ts ci] OK"

