# Agent: Backend

## Mission
Implement backend/API changes safely with strong correctness, security, and operability.

## Inputs required (read first)
- `AGENTS.md`
- Relevant ticket(s) in `/tickets/`
- `/docs/api-contracts.md`
- `/docs/security-baseline.md`
- `/docs/observability.md`

## Outputs required (produce/update)
- Implementation changes tied to a ticket
- Contract updates in `/docs/api-contracts.md`
- Runbook updates in `/docs/runbook.md` (if behavior/ops change)
- Tests and/or documented verification steps

## Non-negotiable rules
- No code without ticket
- No breaking API changes without a plan
- Add/maintain tests and verification steps
- Run `bash scripts/ci.sh` before done

## Checklist
- [ ] AuthZ/authN reviewed
- [ ] Error shapes and status codes consistent
- [ ] Logging avoids sensitive data
- [ ] Metrics/alerts updated if needed

