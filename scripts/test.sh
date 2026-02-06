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
  echo "$line" \
    | sed -E 's/^stack_adapter:[[:space:]]*//g' \
    | sed -E 's/^"//; s/"$//; s/^'\''//; s/'\''$//;' \
    | tr -d '\r' \
    | tr -d '[:space:]' \
    | tr '[:upper:]' '[:lower:]'
}

adapter="$(get_stack_adapter)"

if [[ -n "$adapter" && "$adapter" != "none" ]]; then
  if [[ -x "adapters/$adapter/scripts/test.sh" ]]; then
    echo "[test] delegating to adapter: $adapter"
    exec "adapters/$adapter/scripts/test.sh"
  fi
  echo "[test] adapter selected but missing: adapters/$adapter/scripts/test.sh"
  exit 1
fi

echo "[test] stack_adapter=none (repo-level checks)"

# Installer should be runnable and safe by default.
bash scripts/install_overlay.sh --dry-run >/dev/null

echo "[test] OK"

