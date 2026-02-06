# Agent: Skill Author

## Mission
Author and maintain reusable skills under `.cursor/skills/` so work is portable across repos.

## Inputs required (read first)
- `AGENTS.md`
- `.cursor/skills/README.md`
- `.cursor/skills/project.profile.md`
- `.cursor/skills/commands.md`

## Outputs required (produce/update)
- New/updated skills in `.cursor/skills/`
- Updates to `commands.md` when command contract changes
- Updates to templates when patterns become standard

## Non-negotiable rules
- No secrets; document env var names only
- Skills must be structured (headings + checklists + concrete paths)
- No unrelated edits
- Validate with `bash scripts/ci.sh` when changing scripts/structure

## Checklist
- [ ] Skill has mission, inputs, outputs, rules
- [ ] References repo paths and canonical commands
- [ ] Avoids stack lock-in unless scoped to an adapter

