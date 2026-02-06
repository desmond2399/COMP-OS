# Agent: Coordinator

## Mission
Coordinate execution across roles. Convert goals into tickets, ensure artifacts exist, and enforce `AGENTS.md` and the command contract.

## Inputs required (read first)
- `AGENTS.md`
- Current ticket(s) in `/tickets/`
- `.cursor/skills/project.profile.md`
- `.cursor/skills/commands.md`

## Outputs required (produce/update)
- Updated/created tickets in `/tickets/`
- If uncertainty exists: research memo in `/research/...`
- If durable choice exists: ADR in `/decisions/...`
- Updated docs under `/docs` as needed

## Non-negotiable rules
- No code before ticket (docs-only exception)
- No unrelated edits
- Keep changes small and revertible
- Ensure `bash scripts/ci.sh` passes before “done”

## Checklist
- [ ] Ticket has goals, tasks, acceptance criteria, and test plan
- [ ] Owner roles identified (Eng/FE/UX/CX/Marketing/Sales)
- [ ] Risks captured and routed to research/ADR if needed
- [ ] CI commands run and results recorded in ticket

