#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

profile_file=".cursor/skills/project.profile.md"

get_stack_adapter() {
  if [[ ! -f "$profile_file" ]]; then
    echo "none"
    return 0
  fi

  local line
  line="$(grep -E '^stack_adapter:' "$profile_file" 2>/dev/null || true)"
  if [[ -z "$line" ]]; then
    echo "none"
    return 0
  fi

  # stack_adapter: "node-ts"
  echo "$line" \
    | sed -E 's/^stack_adapter:[[:space:]]*//g' \
    | sed -E 's/^"//; s/"$//; s/^'\''//; s/'\''$//;' \
    | tr -d '\r' \
    | tr -d '[:space:]' \
    | tr '[:upper:]' '[:lower:]'
}

adapter="$(get_stack_adapter)"

if [[ -n "$adapter" && "$adapter" != "none" ]]; then
  if [[ -x "adapters/$adapter/scripts/lint.sh" ]]; then
    echo "[lint] delegating to adapter: $adapter"
    exec "adapters/$adapter/scripts/lint.sh"
  fi
  echo "[lint] adapter selected but missing: adapters/$adapter/scripts/lint.sh"
  exit 1
fi

echo "[lint] stack_adapter=none (repo-level checks)"

fail=0

require_executable() {
  local f="$1"
  if [[ ! -f "$f" ]]; then
    echo "[lint] missing script: $f"
    fail=1
    return 0
  fi
  if [[ ! -x "$f" ]]; then
    echo "[lint] script not executable: $f"
    fail=1
  fi
  if ! head -n 1 "$f" | grep -q '^#!/usr/bin/env bash$'; then
    echo "[lint] script missing bash shebang: $f"
    fail=1
  fi
}

require_heading() {
  local f="$1"
  local h="$2"
  if [[ ! -f "$f" ]]; then
    echo "[lint] missing file: $f"
    fail=1
    return 0
  fi
  if ! grep -qF "$h" "$f"; then
    echo "[lint] missing heading '$h' in $f"
    fail=1
  fi
}

require_executable "scripts/ci.sh"
require_executable "scripts/lint.sh"
require_executable "scripts/test.sh"
require_executable "scripts/new_ticket.sh"
require_executable "scripts/new_feature.sh"
require_executable "scripts/install_overlay.sh"

require_heading "tickets/_template.md" "## Acceptance criteria"
require_heading "specs/_template.md" "## Goals"
require_heading "decisions/adr_template.md" "## Decision"
require_heading "research/_template-memo.md" "## Findings"

# Very lightweight markdown sanity checks (no external deps)
# (exclude overlay state folder, which intentionally contains tabs in the manifest)
if grep -RIn --exclude-dir .git --exclude-dir node_modules --exclude-dir .company-os $'\t' . >/dev/null 2>&1; then
  echo "[lint] tab characters found in repo (prefer spaces)"
  fail=1
fi

if [[ "$fail" -ne 0 ]]; then
  echo "[lint] FAIL"
  exit 1
fi

echo "[lint] OK"

