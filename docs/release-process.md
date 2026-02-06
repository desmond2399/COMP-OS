# Release process

## Release types
- **Patch**: bug fixes, no breaking changes
- **Minor**: backwards-compatible features
- **Major**: breaking changes (requires explicit migration/rollout plan)

## Standard flow
1) Ensure ticket(s) are complete and linked
2) Run `bash scripts/ci.sh`
3) Update release notes (or ticket summary)
4) Deploy/release per project conventions
5) Verify post-release checks
6) Monitor and capture follow-ups

## Post-release verification checklist
- [ ] Primary user journey works
- [ ] Error rates stable
- [ ] Key metrics stable (see `/analytics`)
- [ ] Support readiness confirmed (see `/cx`)

