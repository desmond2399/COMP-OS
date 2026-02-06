# Event tracking plan

## Goals
- Measure activation and retention
- Validate product hypotheses
- Support debugging and customer support

## Event schema standard
Required fields:
- `event_name`
- `timestamp`
- `user_id` (if permitted)
- `anonymous_id` (if used)
- `session_id` (if used)
- `properties` (object)

## Events
| Event | When fired | Properties | Owner | Notes |
|------|------------|------------|-------|-------|
|      |            |            |       |       |

## Privacy
- Avoid logging sensitive content.
- Document PII in `.cursor/skills/project.profile.md` risk flags.

