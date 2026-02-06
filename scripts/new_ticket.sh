#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ $# -lt 1 ]]; then
  echo "usage: bash scripts/new_ticket.sh \"Ticket title\""
  exit 2
fi

title="$*"

slugify() {
  echo "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g' \
    | sed -E 's/^-+//; s/-+$//; s/-{2,}/-/g'
}

max=0
shopt -s nullglob
for f in tickets/[0-9][0-9][0-9]-*.md; do
  base="${f##*/}"
  n="${base:0:3}"
  if [[ "$n" =~ ^[0-9]{3}$ ]]; then
    if ((10#$n > max)); then
      max=$((10#$n))
    fi
  fi
done
shopt -u nullglob

next=$((max + 1))
nnn="$(printf "%03d" "$next")"
slug="$(slugify "$title")"

out="tickets/${nnn}-${slug}.md"
if [[ -e "$out" ]]; then
  echo "ticket already exists: $out"
  exit 1
fi

if [[ ! -f "tickets/_template.md" ]]; then
  echo "missing tickets/_template.md"
  exit 1
fi

sed -e "s/<NNN>/${nnn}/g" -e "s/<title>/${title}/g" tickets/_template.md > "$out"

echo "created: $out"

