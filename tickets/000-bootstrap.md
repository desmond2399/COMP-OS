# Ticket: 000 — Bootstrap (Company OS takeover)

## Goals
- Establish a shared operating baseline for this repo (Company OS)
- Produce an initial system inventory and risk picture
- Select a stack adapter (or explicitly choose `none`) and verify command contract

## Inventory checklist (system map)
Create a system map that answers:
- Entry points (apps/services, CLI tools, cron/jobs)
- Primary user journeys and critical paths
- Data stores (DBs, queues, caches, object storage)
- External dependencies (APIs, SaaS, auth providers)
- Infra/runtime (cloud provider, containers, serverless, CI/CD)
- Deployment topology (environments, regions, tenancy)
- Observability (logs/metrics/traces, dashboards, alerts)
- Security posture (PII, authN/authZ, secrets management)

## Required outputs (must create/update)
- [ ] `/docs/system-map.md`
- [ ] `/docs/risk-register.md`
- [ ] `.cursor/skills/project.profile.md` filled with real values
- [ ] `.cursor/skills/commands.md` verified (commands correct for this repo)
- [ ] One stack adapter selected (or `none`) and scripts verified accordingly

## Researcher tasks (must produce)
- [ ] `research/tech/current-state-memo.md` (use `/research/_template-memo.md`)
- [ ] `research/market/positioning-assumptions-memo.md` (use `/research/_template-memo.md`)

## Decision tasks
- [ ] Create at least **1 ADR** in `/decisions/` if any major architectural choice exists or is newly introduced during bootstrap

## Acceptance criteria
- [ ] All required outputs exist with meaningful content (not placeholders)
- [ ] `bash scripts/ci.sh` passes

## How to test
Commands:
- `bash scripts/ci.sh`

Verification:
- Confirm all outputs are present and linked from the ticket
- Confirm chosen adapter behavior matches repo reality

