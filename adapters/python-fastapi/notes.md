# Adapter: python-fastapi

## Purpose
Delegate `scripts/*` to Python/FastAPI project commands when `stack_adapter: "python-fastapi"` is set in `.cursor/skills/project.profile.md`.

## Expected conventions (adjust to your repo)
- Lint: `python -m ruff check .` (or equivalent)
- Test: `python -m pytest`

If your repo differs, update `adapters/python-fastapi/scripts/*.sh` accordingly.

