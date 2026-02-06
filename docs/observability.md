# Observability

## Goals
- Detect regressions quickly
- Diagnose issues with minimal guesswork
- Measure product/system health

## Signals
### Logs
- Standard fields (timestamp, severity, request_id, user_id if allowed, component)
- Sensitive data redaction rules

### Metrics
- Golden signals (latency, traffic, errors, saturation)
- Product KPIs (see `/analytics`)

### Traces
- Trace propagation standards
- Sampling strategy

## Alerts
- Alert criteria and severity levels
- On-call routing (if applicable)

## Dashboards
Link to dashboards doc: `/analytics/dashboards.md`

