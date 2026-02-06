#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Company OS overlay installer

Usage:
  bash scripts/install_overlay.sh [--dry-run] [--target-dir <dir>]

Options:
  --dry-run         Print planned actions without writing files
  --target-dir DIR  Install into DIR (default: current directory)

Behavior:
  - Creates required folders and template files.
  - Does not overwrite customized files:
    - writes missing files
    - overwrites only if file matches previously-installed template checksum
    - otherwise writes <path>.new and prints merge instructions
  - Special handling for AGENTS.md: if present, appends a small "Company OS installed" block once.
EOF
}

DRY_RUN=0
TARGET_DIR="."

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --target-dir)
      TARGET_DIR="${2:-}"
      if [[ -z "$TARGET_DIR" ]]; then
        echo "missing value for --target-dir"
        exit 2
      fi
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown argument: $1"
      usage
      exit 2
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

candidate_root="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_ROOT=""
if [[ -f "$candidate_root/AGENTS.md" && -f "$candidate_root/docs/operating-system.md" && -d "$candidate_root/.cursor" ]]; then
  TEMPLATE_ROOT="$candidate_root"
fi

sha_of_file() {
  sha256sum "$1" | awk '{print $1}'
}

sha_of_string() {
  printf '%s' "$1" | sha256sum | awk '{print $1}'
}

embedded_template() {
  # Print template content to stdout for a given relative path.
  local p="$1"
  case "$p" in
    "AGENTS.md") cat <<'EOF'
# AGENTS.md — Company OS governance contract

## Purpose
This repository is a **Company OS starter template** and also ships an **overlay installer** (`scripts/install_overlay.sh`) that can be run inside an existing repo to install the Company OS structure and bootstrap ticketing.

## Non-negotiable rules
- **No code before ticket**: Any change that affects behavior must be attached to a ticket in `/tickets/` (or a referenced external ticket ID). Documentation-only edits are allowed without a ticket.
- **Small change rule**: Keep changes small and reviewable. Prefer incremental commits and avoid unrelated edits.
- **Definition of Done is enforced**: Work is not “done” until `scripts/ci.sh` passes locally/CI.

## Where artifacts live
All deliverables are stored as markdown in-repo:
- **System docs**: `/docs`
- **Specs**: `/specs`
- **Tickets**: `/tickets`
- **Decisions (ADRs)**: `/decisions`
- **Research memos**: `/research` (`/tech`, `/market`, `/users`)
- **UX**: `/ux`
- **CX**: `/cx`
- **Marketing**: `/marketing`
- **Sales**: `/sales`
- **Analytics**: `/analytics`

## Command contract (must exist and remain stable)
- `scripts/lint.sh`
- `scripts/test.sh`
- `scripts/ci.sh`

These scripts must work in a stack-agnostic repo. Stack-specific checks belong in `/adapters/<adapter>/scripts/*` and are selected via `.cursor/skills/project.profile.md`.

## If unsure, research then decide
If you don’t know the correct move:
- Write a short memo in `/research/...` using the template.
- Propose a decision in `/decisions/` using `adr_template.md`.

## Skill Author rules
- Skills must be written under `.cursor/skills/`.
- Skills must be **structured**, **re-usable**, and **portable** across repos.
- Skills must include required inputs/outputs and command references (`.cursor/skills/commands.md`).
EOF
      ;;

    "README.md") cat <<'EOF'
# Company OS Template + Overlay Installer

This repository provides a **stack-agnostic Company Operating System** as:

- **Solution 1 (Starter Template)**: use this repo as the base for a new project.
- **Solution 3 (Overlay Installer)**: copy/run `scripts/install_overlay.sh` inside an existing repo to install the Company OS overlay and create the bootstrap ticket.

## What’s inside
- **Governing contract**: `AGENTS.md`
- **Artifacts**: `/docs`, `/specs`, `/tickets`, `/decisions`, `/research`, `/ux`, `/cx`, `/marketing`, `/sales`, `/analytics`
- **Agent + skills system**: `.cursor/agents`, `.cursor/skills`
- **Command contract**: `scripts/lint.sh`, `scripts/test.sh`, `scripts/ci.sh`
- **Adapters**: `/adapters/node-ts`, `/adapters/python-fastapi` (optional delegation)

## Use as Starter Template (Solution 1)
1) Fill in `.cursor/skills/project.profile.md` (especially `stack_adapter`).
2) Run:

```bash
bash scripts/ci.sh
```

3) Start work from `/tickets/_template.md` (or create a ticket with `scripts/new_ticket.sh`).

## Use as Overlay Installer (Solution 3)
1) Copy `scripts/install_overlay.sh` into your target repo (or distribute internally), then run:

```bash
bash scripts/install_overlay.sh
```

2) Next steps:
- Run `bash scripts/ci.sh`
- Execute `/tickets/000-bootstrap.md`

## Operator commands (Coordinator vocabulary)
Use these “verbs” consistently in tickets and coordination:
- `/intake`: clarify goals, constraints, success metrics
- `/plan`: map work into tickets, risks, dependencies
- `/execute`: implement against a ticket
- `/review`: validate DoD, run CI, produce artifacts
- `/release`: package and ship, create release notes/postmortem
- `/research`: write a memo under `/research`
- `/decision`: write an ADR under `/decisions`
EOF
      ;;

    ".cursor/rules.md") cat <<'EOF'
# Cursor / Codex rules (repo-local)

## Read before acting
Before making changes, read:
- `AGENTS.md`
- The relevant ticket in `/tickets/`
- `.cursor/skills/project.profile.md`

## Hard rules
- **No code before ticket** (see `AGENTS.md`)
- **No unrelated edits**
- **Prefer small, revertible commits**
- **Run `bash scripts/ci.sh` before declaring done**

## If unsure
- Write a memo under `/research`
- Propose an ADR under `/decisions`
EOF
      ;;

    ".cursor/skills/project.profile.md") cat <<'EOF'
# Project profile (template)

product_summary: "<one sentence on what this product is>"
users_icp: "<who uses this; ICP; key jobs-to-be-done>"
business_model: "<how the business makes money>"

# Adapter selection (stack-specific scripts)
# Options: none | node-ts | python-fastapi
stack_adapter: "none"

repo_conventions:
  - "<branching, naming, review, release conventions>"

environments:
  - name: "local"
    notes: "<how to run locally>"
  - name: "staging"
    notes: "<how staging works>"
  - name: "production"
    notes: "<how prod works>"

risk_flags:
  payments: false
  pii: false
  phi: false
  multi_tenant: false
  soc2: false
  other: []
EOF
      ;;

    ".cursor/skills/commands.md") cat <<'EOF'
# Commands (canonical)

This file is the **command source of truth** for this repo.

## Repo-level (always)
- Lint: `bash scripts/lint.sh`
- Test: `bash scripts/test.sh`
- CI: `bash scripts/ci.sh`

## Stack adapter (optional)
If `.cursor/skills/project.profile.md` sets `stack_adapter` to a known adapter, the repo scripts will delegate to:
- `adapters/<adapter>/scripts/lint.sh`
- `adapters/<adapter>/scripts/test.sh`
- `adapters/<adapter>/scripts/ci.sh`

Document the adapter-specific commands in `adapters/<adapter>/notes.md`.

## Dev workflows (fill in)
- Run dev server:
- Run migrations:
- Seed data:
- Build:
- Deploy:
EOF
      ;;

    "docs/operating-system.md") cat <<'EOF'
# Company OS — Operating System

## Intent
This repository defines how the team **plans, builds, reviews, ships, and learns**.

## Operating principles
- Tickets are the unit of work (see `/tickets/`).
- Decisions that constrain future work get an ADR (see `/decisions/`).
- If uncertain, research first (see `/research/`).
- “Done” is objective: `bash scripts/ci.sh` passes (see `/docs/definition-of-done.md`).

## Work loop
1) **Intake**: capture goals, constraints, success metrics.
2) **Plan**: break into tickets; identify risks + dependencies.
3) **Execute**: implement only what the ticket requires.
4) **Review**: check DoD; update docs; add ADRs as needed.
5) **Release**: ship, monitor, write notes.
6) **Learn**: postmortem, metrics, follow-up tickets.

## Artifact map
- System docs: `/docs`
- Specs: `/specs`
- Tickets: `/tickets`
- Decisions: `/decisions`
- Research: `/research`
- UX/CX: `/ux`, `/cx`
- Go-to-market: `/marketing`, `/sales`
- Measurement: `/analytics`
EOF
      ;;

    "docs/definition-of-done.md") cat <<'EOF'
# Definition of Done (DoD)

## Always required
- A ticket exists for the change in `/tickets/` (unless docs-only).
- Scope is minimal and traceable to the ticket.
- `bash scripts/ci.sh` passes.
- Any user/operational impact is documented in `/docs` (runbook notes, rollout notes, etc.).

## If applicable
- ADR written under `/decisions/` for durable architectural choices.
- Observability updates: logs/metrics/traces or a plan under `/docs/observability.md`.
- Security review notes under `/docs/security-baseline.md`.
- UX/CX artifacts updated under `/ux` and `/cx`.
- Marketing/sales enablement updated under `/marketing` and `/sales`.
- Analytics tracking updated under `/analytics`.
EOF
      ;;

    "docs/pr-checklist.md") cat <<'EOF'
# PR / Change Checklist

## Scope + intent
- [ ] Change is attached to a ticket in `/tickets/` (or referenced external ticket)
- [ ] No unrelated edits
- [ ] Small, reviewable diff

## Quality gates
- [ ] `bash scripts/lint.sh` passes
- [ ] `bash scripts/test.sh` passes
- [ ] `bash scripts/ci.sh` passes
EOF
      ;;

    "docs/release-process.md") cat <<'EOF'
# Release process

## Standard flow
1) Ensure ticket(s) are complete and linked
2) Run `bash scripts/ci.sh`
3) Deploy/release per project conventions
4) Verify post-release checks
5) Monitor and capture follow-ups
EOF
      ;;

    "docs/architecture.md") cat <<'EOF'
# Architecture

## System overview
Describe the system at a high level:
- Purpose and primary users
- Key components/services
- Trust boundaries

## Key decisions
Link ADRs in `/decisions/`.
EOF
      ;;

    "docs/frontend-architecture.md") cat <<'EOF'
# Frontend architecture

## Goals
- Performance, accessibility, and maintainability
- Consistent UI patterns and reusable components

## Structure
Describe routing, state, and data fetching conventions.
EOF
      ;;

    "docs/api-contracts.md") cat <<'EOF'
# API contracts

## Principles
- Contracts are versioned and reviewed
- Breaking changes require a migration plan

## Endpoints / interfaces
Document each endpoint or interface with request/response/errors/auth.
EOF
      ;;

    "docs/data-model.md") cat <<'EOF'
# Data model

## Entities
For each entity, document fields, constraints, and ownership.

## Migrations
Document how schema changes are applied and rolled back.
EOF
      ;;

    "docs/observability.md") cat <<'EOF'
# Observability

## Signals
- Logs (structured, no sensitive data)
- Metrics (golden signals + product KPIs)
- Traces (propagation + sampling)
EOF
      ;;

    "docs/security-baseline.md") cat <<'EOF'
# Security baseline

## Principles
- Least privilege
- Secure defaults
- Defense in depth

## Data handling
- Identify PII early
- Encrypt in transit
EOF
      ;;

    "docs/runbook.md") cat <<'EOF'
# Runbook

## Common operations
- Deploy/rollback
- Run migrations
- Incident response basics
EOF
      ;;

    "specs/_template.md") cat <<'EOF'
# Spec: <title>

## Summary

## Goals
- 

## Non-goals
- 
EOF
      ;;

    "tickets/_template.md") cat <<'EOF'
# Ticket: <NNN> — <title>

## Context

## Goals
- 

## Tasks
- [ ] 

## Acceptance criteria
- [ ] `bash scripts/ci.sh` passes
EOF
      ;;

    "tickets/000-bootstrap.md") cat <<'EOF'
# Ticket: 000 — Bootstrap (Company OS takeover)

## Goals
- Establish a shared operating baseline for this repo (Company OS)
- Produce an initial system inventory and risk picture
- Select a stack adapter (or explicitly choose `none`) and verify command contract

## Required outputs (must create/update)
- [ ] `/docs/system-map.md`
- [ ] `/docs/risk-register.md`
- [ ] `.cursor/skills/project.profile.md` filled with real values
- [ ] `.cursor/skills/commands.md` verified (commands correct for this repo)
- [ ] One stack adapter selected (or `none`) and scripts verified accordingly

## Researcher tasks (must produce)
- [ ] `research/tech/current-state-memo.md`
- [ ] `research/market/positioning-assumptions-memo.md`

## Decision tasks
- [ ] Create at least **1 ADR** in `/decisions/` if any major architectural choice exists

## Acceptance criteria
- [ ] All required outputs exist with meaningful content
- [ ] `bash scripts/ci.sh` passes
EOF
      ;;

    "decisions/adr_template.md") cat <<'EOF'
# ADR <NNN>: <title>

## Status
Proposed | Accepted | Rejected | Superseded

## Context

## Decision

## Consequences
EOF
      ;;

    "research/_template-memo.md") cat <<'EOF'
# Research memo: <title>

## Question

## Summary (TL;DR)

## Findings
- 
EOF
      ;;

    "research/tech/.gitkeep"|"research/market/.gitkeep"|"research/users/.gitkeep") printf '%s\n' "" ;;

    "ux/ui-copy.md") cat <<'EOF'
# UI copy guidelines

## Goals
- Clear, concise, consistent
- Use user language, avoid internal jargon
EOF
      ;;

    "ux/flows/.gitkeep"|"ux/research/.gitkeep"|"ux/accessibility/.gitkeep") printf '%s\n' "" ;;

    "cx/journey-map.md") cat <<'EOF'
# Customer journey map

## Stages
1) Awareness
2) Consideration
3) Activation
4) Habit / retention
EOF
      ;;

    "cx/support-macros.md") cat <<'EOF'
# Support macros

## Principles
- Empathy first
- Provide next steps
EOF
      ;;

    "cx/retention-playbooks.md") cat <<'EOF'
# Retention playbooks

## Signals to watch
- Drop in activation
- Drop in retention
EOF
      ;;

    "marketing/brand/positioning.md") cat <<'EOF'
# Positioning

## Target user / ICP

## Value proposition
EOF
      ;;

    "marketing/brand/messaging-house.md") cat <<'EOF'
# Messaging house

## One-liner

## Pillars
EOF
      ;;

    "marketing/brand/voice-and-tone.md") cat <<'EOF'
# Voice and tone

## Voice attributes
- Clear and direct
EOF
      ;;

    "marketing/launches/_launch-packet-template/brief.md"|"marketing/launches/_launch-packet-template/messaging.md"|"marketing/launches/_launch-packet-template/assets-checklist.md"|"marketing/launches/_launch-packet-template/landing-page-copy.md"|"marketing/launches/_launch-packet-template/email-sequence.md"|"marketing/launches/_launch-packet-template/sales-enablement.md"|"marketing/launches/_launch-packet-template/tracking-plan.md"|"marketing/launches/_launch-packet-template/postmortem.md")
      cat <<EOF
# $(basename "$p" .md | tr '-' ' ' | tr '[:lower:]' '[:upper:]')

(Template installed by Company OS — fill in for your launch.)
EOF
      ;;

    "marketing/content/calendar.md") cat <<'EOF'
# Content calendar

| Date | Theme | Asset | Owner | Status |
|------|-------|-------|-------|--------|
|      |       |       |       |        |
EOF
      ;;

    "marketing/content/briefs/.gitkeep"|"marketing/copy/.gitkeep") printf '%s\n' "" ;;

    "sales/sales-playbook.md") cat <<'EOF'
# Sales playbook

## Discovery framework
- Problem
- Current workflow
- Success criteria
EOF
      ;;

    "sales/pipeline-stages.md"|"sales/qualification.md"|"sales/pricing-and-packaging.md"|"sales/outbound/sequences.md"|"sales/outbound/objection-handling.md"|"sales/cs/onboarding.md"|"sales/cs/health-score.md")
      cat <<EOF
# $(basename "$p" .md | tr '-' ' ' | sed -E 's/^[a-z]/\U&/g')

(Template installed by Company OS — fill in for your sales process.)
EOF
      ;;

    "analytics/north-star-metric.md") cat <<'EOF'
# North Star Metric

## Definition
EOF
      ;;

    "analytics/event-tracking-plan.md"|"analytics/dashboards.md")
      cat <<EOF
# $(basename "$p" .md | tr '-' ' ' | sed -E 's/^[a-z]/\U&/g')

(Template installed by Company OS — fill in for your product.)
EOF
      ;;

    # Minimal subset of agent contracts (enough for portability); full versions live in the template repo.
    ".cursor/agents/coordinator.md"|".cursor/agents/skill-author.md"|".cursor/agents/researcher.md"|".cursor/agents/architect.md"|".cursor/agents/backend.md"|".cursor/agents/data.md"|".cursor/agents/security.md"|".cursor/agents/devops.md"|".cursor/agents/qa.md"|".cursor/agents/observability.md"|".cursor/agents/frontend-architect.md"|".cursor/agents/frontend.md"|".cursor/agents/design-systems.md"|".cursor/agents/ux-designer.md"|".cursor/agents/ux-researcher.md"|".cursor/agents/cx.md"|".cursor/agents/marketing-strategist.md"|".cursor/agents/copywriter.md"|".cursor/agents/growth.md"|".cursor/agents/sales-lead.md")
      cat <<EOF
# Agent: $(basename "$p" .md | tr '-' ' ' | sed -E 's/\b(.)/\U\1/g')

## Mission

## Inputs required (read first)
- \`AGENTS.md\`
- Relevant ticket(s) in \`/tickets/\`

## Outputs required (produce/update)

## Non-negotiable rules
- No code before ticket
- No unrelated edits
- Run \`bash scripts/ci.sh\` before done

## Checklist
- [ ] Outputs produced
- [ ] DoD met
EOF
      ;;

    ".cursor/skills/README.md"|".cursor/skills/stack.template.md"|".cursor/skills/domain.template.md"|".cursor/skills/agent.researcher.md"|".cursor/skills/agent.skill-author.md"|".cursor/skills/team.ux.md"|".cursor/skills/team.cx.md"|".cursor/skills/team.marketing.md"|".cursor/skills/team.sales.md"|".cursor/skills/team.frontend.md")
      cat <<EOF
# $(basename "$p")

(Template installed by Company OS — see the Company OS template repo for full content.)
EOF
      ;;

    # Scripts: embedded so the installer can be copied standalone.
    "scripts/ci.sh") cat <<'EOF'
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
EOF
      ;;

    "scripts/lint.sh") cat <<'EOF'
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

if grep -RIn --exclude-dir .git --exclude-dir node_modules --exclude-dir .company-os $'\t' . >/dev/null 2>&1; then
  echo "[lint] tab characters found in repo (prefer spaces)"
  fail=1
fi

if [[ "$fail" -ne 0 ]]; then
  echo "[lint] FAIL"
  exit 1
fi

echo "[lint] OK"
EOF
      ;;

    "scripts/test.sh") cat <<'EOF'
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

bash scripts/install_overlay.sh --dry-run >/dev/null

echo "[test] OK"
EOF
      ;;

    "scripts/new_ticket.sh") cat <<'EOF'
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
EOF
      ;;

    "scripts/new_feature.sh") cat <<'EOF'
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
EOF
      ;;

    "adapters/node-ts/notes.md"|"adapters/python-fastapi/notes.md") cat <<EOF
# Adapter notes
(Installed by Company OS. Customize for your repo.)
EOF
      ;;
    "adapters/node-ts/scripts/lint.sh"|"adapters/node-ts/scripts/test.sh"|"adapters/node-ts/scripts/ci.sh"|"adapters/python-fastapi/scripts/lint.sh"|"adapters/python-fastapi/scripts/test.sh"|"adapters/python-fastapi/scripts/ci.sh")
      cat <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
echo "Adapter script installed by Company OS. Customize for your repo."
exit 0
EOF
      ;;

    *)
      return 1
      ;;
  esac
}

get_template_content() {
  local p="$1"
  if [[ -n "$TEMPLATE_ROOT" && -f "$TEMPLATE_ROOT/$p" ]]; then
    cat "$TEMPLATE_ROOT/$p"
    return 0
  fi
  embedded_template "$p"
}

get_template_sha() {
  local p="$1"
  if [[ -n "$TEMPLATE_ROOT" && -f "$TEMPLATE_ROOT/$p" ]]; then
    sha_of_file "$TEMPLATE_ROOT/$p"
    return 0
  fi
  local content
  content="$(get_template_content "$p")"
  sha_of_string "$content"
}

company_dir="$TARGET_DIR/.company-os"
manifest_path="$company_dir/overlay-manifest.tsv"
tmp_manifest="$company_dir/overlay-manifest.tsv.tmp"

declare -A prev
if [[ -f "$manifest_path" ]]; then
  while IFS=$'\t' read -r p sha; do
    [[ -z "${p:-}" ]] && continue
    prev["$p"]="$sha"
  done < "$manifest_path"
fi

declare -A next
for k in "${!prev[@]}"; do
  next["$k"]="${prev[$k]}"
done

mkdirp() {
  local d="$1"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    return 0
  fi
  mkdir -p "$d"
}

write_file() {
  local p="$1"
  local content="$2"
  local dest="$TARGET_DIR/$p"
  mkdirp "$(dirname "$dest")"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    return 0
  fi
  printf '%s' "$content" > "$dest"
}

note_change() {
  local kind="$1"
  local p="$2"
  changes+=("$kind\t$p")
}

changes=()

managed_paths=(
  "README.md"
  ".cursor/rules.md"
  ".cursor/skills/README.md"
  ".cursor/skills/project.profile.md"
  ".cursor/skills/commands.md"
  ".cursor/skills/stack.template.md"
  ".cursor/skills/domain.template.md"
  ".cursor/skills/agent.researcher.md"
  ".cursor/skills/agent.skill-author.md"
  ".cursor/skills/team.ux.md"
  ".cursor/skills/team.cx.md"
  ".cursor/skills/team.marketing.md"
  ".cursor/skills/team.sales.md"
  ".cursor/skills/team.frontend.md"
  ".cursor/agents/coordinator.md"
  ".cursor/agents/skill-author.md"
  ".cursor/agents/researcher.md"
  ".cursor/agents/architect.md"
  ".cursor/agents/backend.md"
  ".cursor/agents/data.md"
  ".cursor/agents/security.md"
  ".cursor/agents/devops.md"
  ".cursor/agents/qa.md"
  ".cursor/agents/observability.md"
  ".cursor/agents/frontend-architect.md"
  ".cursor/agents/frontend.md"
  ".cursor/agents/design-systems.md"
  ".cursor/agents/ux-designer.md"
  ".cursor/agents/ux-researcher.md"
  ".cursor/agents/cx.md"
  ".cursor/agents/marketing-strategist.md"
  ".cursor/agents/copywriter.md"
  ".cursor/agents/growth.md"
  ".cursor/agents/sales-lead.md"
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
  "research/tech/.gitkeep"
  "research/market/.gitkeep"
  "research/users/.gitkeep"
  "ux/ui-copy.md"
  "ux/flows/.gitkeep"
  "ux/research/.gitkeep"
  "ux/accessibility/.gitkeep"
  "cx/journey-map.md"
  "cx/support-macros.md"
  "cx/retention-playbooks.md"
  "marketing/brand/positioning.md"
  "marketing/brand/messaging-house.md"
  "marketing/brand/voice-and-tone.md"
  "marketing/launches/_launch-packet-template/brief.md"
  "marketing/launches/_launch-packet-template/messaging.md"
  "marketing/launches/_launch-packet-template/assets-checklist.md"
  "marketing/launches/_launch-packet-template/landing-page-copy.md"
  "marketing/launches/_launch-packet-template/email-sequence.md"
  "marketing/launches/_launch-packet-template/sales-enablement.md"
  "marketing/launches/_launch-packet-template/tracking-plan.md"
  "marketing/launches/_launch-packet-template/postmortem.md"
  "marketing/content/calendar.md"
  "marketing/content/briefs/.gitkeep"
  "marketing/copy/.gitkeep"
  "sales/sales-playbook.md"
  "sales/pipeline-stages.md"
  "sales/qualification.md"
  "sales/pricing-and-packaging.md"
  "sales/outbound/sequences.md"
  "sales/outbound/objection-handling.md"
  "sales/cs/onboarding.md"
  "sales/cs/health-score.md"
  "analytics/north-star-metric.md"
  "analytics/event-tracking-plan.md"
  "analytics/dashboards.md"
  "adapters/node-ts/notes.md"
  "adapters/node-ts/scripts/lint.sh"
  "adapters/node-ts/scripts/test.sh"
  "adapters/node-ts/scripts/ci.sh"
  "adapters/python-fastapi/notes.md"
  "adapters/python-fastapi/scripts/lint.sh"
  "adapters/python-fastapi/scripts/test.sh"
  "adapters/python-fastapi/scripts/ci.sh"
  "scripts/ci.sh"
  "scripts/lint.sh"
  "scripts/test.sh"
  "scripts/new_ticket.sh"
  "scripts/new_feature.sh"
)

install_managed_file() {
  local p="$1"
  local dest="$TARGET_DIR/$p"
  local tmpl_sha
  tmpl_sha="$(get_template_sha "$p")"

  local tmpl_content
  tmpl_content="$(get_template_content "$p")"

  if [[ ! -f "$dest" ]]; then
    write_file "$p" "$tmpl_content"
    next["$p"]="$tmpl_sha"
    note_change "created" "$p"
    return 0
  fi

  local cur_sha
  cur_sha="$(sha_of_file "$dest")"

  if [[ "$cur_sha" == "$tmpl_sha" ]]; then
    next["$p"]="$tmpl_sha"
    note_change "ok" "$p"
    return 0
  fi

  local prev_sha="${prev[$p]:-}"
  if [[ -n "$prev_sha" && "$cur_sha" == "$prev_sha" ]]; then
    # Previously installed template unchanged by user; safe to update.
    write_file "$p" "$tmpl_content"
    next["$p"]="$tmpl_sha"
    note_change "updated" "$p"
    return 0
  fi

  local new_path="${dest}.new"
  if [[ -f "$new_path" ]]; then
    local new_sha
    new_sha="$(sha_of_file "$new_path")"
    if [[ "$new_sha" == "$tmpl_sha" ]]; then
      note_change "custom" "$p"
      return 0
    fi
  fi

  if [[ "$DRY_RUN" -eq 0 ]]; then
    mkdir -p "$(dirname "$new_path")"
    printf '%s' "$tmpl_content" > "$new_path"
  fi
  note_change "wrote-new" "$p"
}

install_agents_md() {
  local p="AGENTS.md"
  local dest="$TARGET_DIR/$p"

  if [[ ! -f "$dest" ]]; then
    write_file "$p" "$(get_template_content "$p")"
    note_change "created" "$p"
    return 0
  fi

  local marker="<!-- company-os:installed -->"
  if grep -qF "$marker" "$dest"; then
    note_change "ok" "$p"
    return 0
  fi

  if [[ "$DRY_RUN" -eq 0 ]]; then
    cat >> "$dest" <<'EOF'

<!-- company-os:installed -->
## Company OS overlay installed
This repo has the Company OS overlay installed. Artifacts live under `/docs`, `/specs`, `/tickets`, `/decisions`, `/research`, `/ux`, `/cx`, `/marketing`, `/sales`, `/analytics`.

Next steps:
- Run `bash scripts/ci.sh`
- Execute `/tickets/000-bootstrap.md`
<!-- /company-os:installed -->
EOF
  fi

  note_change "appended" "$p"
}

echo "[overlay] target: $TARGET_DIR"
if [[ -n "$TEMPLATE_ROOT" ]]; then
  echo "[overlay] template root: $TEMPLATE_ROOT"
else
  echo "[overlay] template root: (embedded fallback)"
fi

mkdirp "$company_dir"

install_agents_md

for p in "${managed_paths[@]}"; do
  install_managed_file "$p"
done

# Ensure installer itself is present under scripts/ (without overwriting).
installer_dest="$TARGET_DIR/scripts/install_overlay.sh"
if [[ ! -f "$installer_dest" ]]; then
  if [[ "$DRY_RUN" -eq 0 ]]; then
    mkdir -p "$(dirname "$installer_dest")"
    cp "$SCRIPT_DIR/install_overlay.sh" "$installer_dest" 2>/dev/null || cp "$0" "$installer_dest"
  fi
  note_change "created" "scripts/install_overlay.sh"
else
  note_change "ok" "scripts/install_overlay.sh"
fi

# Write manifest
if [[ "$DRY_RUN" -eq 0 ]]; then
  : > "$tmp_manifest"
  for p in "${!next[@]}"; do
    printf '%s\t%s\n' "$p" "${next[$p]}" >> "$tmp_manifest"
  done
  mv "$tmp_manifest" "$manifest_path"
fi

# Make scripts executable (best-effort)
if [[ "$DRY_RUN" -eq 0 ]]; then
  chmod +x \
    "$TARGET_DIR/scripts/ci.sh" \
    "$TARGET_DIR/scripts/lint.sh" \
    "$TARGET_DIR/scripts/test.sh" \
    "$TARGET_DIR/scripts/new_ticket.sh" \
    "$TARGET_DIR/scripts/new_feature.sh" \
    "$TARGET_DIR/scripts/install_overlay.sh" \
    "$TARGET_DIR/adapters/node-ts/scripts/lint.sh" \
    "$TARGET_DIR/adapters/node-ts/scripts/test.sh" \
    "$TARGET_DIR/adapters/node-ts/scripts/ci.sh" \
    "$TARGET_DIR/adapters/python-fastapi/scripts/lint.sh" \
    "$TARGET_DIR/adapters/python-fastapi/scripts/test.sh" \
    "$TARGET_DIR/adapters/python-fastapi/scripts/ci.sh" \
    2>/dev/null || true
fi

echo "[overlay] changes:"
printf '%b\n' "${changes[@]}" | sed -E 's/\t/  /g'

echo
echo "[overlay] next steps:"
echo "- Run: bash scripts/ci.sh"
echo "- Then execute: tickets/000-bootstrap.md"

exit 0

