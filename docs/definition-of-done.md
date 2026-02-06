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

## Release-ready checklist
- Risks documented (`/docs/risk-register.md` once created).
- Rollback plan included (ticket or runbook).
- Post-release verification steps written and executed.

