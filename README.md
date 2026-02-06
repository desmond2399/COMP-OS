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
- `/intake`: clarify goals, constraints, and success metrics
- `/plan`: map work into tickets, risks, dependencies
- `/execute`: implement against a ticket
- `/review`: validate DoD, run CI, produce artifacts
- `/release`: package and ship, create release notes/postmortem
- `/research`: write a memo under `/research`
- `/decision`: write an ADR under `/decisions`

