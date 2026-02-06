# Security baseline

## Principles
- Least privilege
- Secure defaults
- Defense in depth

## Data handling
- Identify PII/PHI/PCI early (see `.cursor/skills/project.profile.md` risk flags)
- Encrypt in transit
- Encrypt at rest (where applicable)
- Retention and deletion requirements

## AuthN/AuthZ
- Authentication mechanisms
- Authorization model (RBAC/ABAC)
- Session/token handling

## Dependencies and supply chain
- Pin and audit dependencies where possible
- Keep secrets out of repo (use environment variables/secret manager)

## Secure development
- Threat model for major features
- Review checklist for security-sensitive changes

