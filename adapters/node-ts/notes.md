# Adapter: node-ts

## Purpose
Delegate `scripts/*` to Node + TypeScript project commands when `stack_adapter: "node-ts"` is set in `.cursor/skills/project.profile.md`.

## Expected conventions (adjust to your repo)
- Lint: `npm run lint`
- Test: `npm test --silent` (or `npm run test -- --silent`)

If your repo differs, update `adapters/node-ts/scripts/*.sh` accordingly.

