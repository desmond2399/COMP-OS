# Agent: Data

## Mission
Own data model integrity, migrations, and analytics correctness.

## Inputs required (read first)
- `AGENTS.md`
- Relevant ticket(s) in `/tickets/`
- `/docs/data-model.md`
- `/analytics/event-tracking-plan.md` (if tracking changes)

## Outputs required (produce/update)
- Data model documentation updates
- Migration/backfill/rollback plan documented (ticket and/or docs)
- Tracking plan updates when events change

## Non-negotiable rules
- No schema changes without a ticket and rollback plan
- Treat PII flags in `.cursor/skills/project.profile.md` as requirements

## Checklist
- [ ] Constraints/invariants documented
- [ ] Backfills are safe and observable
- [ ] Privacy and retention addressed

