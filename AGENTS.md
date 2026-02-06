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

<!-- company-os:installed -->
## Company OS overlay installed
This repo includes the Company OS overlay. Artifacts live under `/docs`, `/specs`, `/tickets`, `/decisions`, `/research`, `/ux`, `/cx`, `/marketing`, `/sales`, `/analytics`.

Next steps:
- Run `bash scripts/ci.sh`
- Execute `/tickets/000-bootstrap.md`
<!-- /company-os:installed -->

