#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$ROOT_DIR"

echo "[ci] repo: $ROOT_DIR"

required_dirs=(
  ".cursor"
  "adapters"
  "analytics"
  "cx"
  "decisions"
  "docs"
  "marketing"
  "research"
  "sales"
  "scripts"
  "specs"
  "tickets"
  "ux"
)

required_files=(
  "AGENTS.md"
  "README.md"
  ".cursor/rules.md"
  ".cursor/skills/project.profile.md"
  ".cursor/skills/commands.md"
  "docs/operating-system.md"
  "docs/definition-of-done.md"
  "docs/pr-checklist.md"
  "docs/release-process.md"
  "docs/architecture.md"
  "docs/frontend-architecture.md"
  "docs/api-contracts.md"
  "docs/data-model.md"
  "docs/observability.md"
  "docs/security-baseline.md"
  "docs/runbook.md"
  "specs/_template.md"
  "tickets/_template.md"
  "tickets/000-bootstrap.md"
  "decisions/adr_template.md"
  "research/_template-memo.md"
  "ux/ui-copy.md"
  "cx/journey-map.md"
  "marketing/brand/positioning.md"
  "sales/sales-playbook.md"
  "analytics/north-star-metric.md"
)

missing=0

for d in "${required_dirs[@]}"; do
  if [[ ! -d "$d" ]]; then
    echo "[ci] missing dir: $d"
    missing=1
  fi
done

for f in "${required_files[@]}"; do
  if [[ ! -f "$f" ]]; then
    echo "[ci] missing file: $f"
    missing=1
  fi
done

if [[ "$missing" -ne 0 ]]; then
  echo "[ci] FAIL: missing required structure"
  exit 1
fi

echo "[ci] running lint..."
bash scripts/lint.sh

echo "[ci] running tests..."
bash scripts/test.sh

echo "[ci] OK"

