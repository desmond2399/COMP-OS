#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ $# -lt 1 ]]; then
  echo "usage: bash scripts/new_feature.sh \"Feature title\""
  exit 2
fi

title="$*"

slugify() {
  echo "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g' \
    | sed -E 's/^-+//; s/-+$//; s/-{2,}/-/g'
}

slug="$(slugify "$title")"

echo "[new_feature] creating ticket..."
ticket_path="$(bash scripts/new_ticket.sh "$title" | sed -E 's/^created:[[:space:]]+//')"

echo "[new_feature] creating spec..."
spec_path="specs/${slug}.md"
if [[ -e "$spec_path" ]]; then
  echo "spec already exists: $spec_path"
  exit 1
fi

sed -e "s/<title>/${title}/g" specs/_template.md > "$spec_path"

echo "created: $spec_path"
echo "next: link spec from ticket: $ticket_path"

