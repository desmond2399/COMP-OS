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

