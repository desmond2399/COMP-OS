# Project profile (template)

product_summary: "<one sentence on what this product is>"
users_icp: "<who uses this; ICP; key jobs-to-be-done>"
business_model: "<how the business makes money>"

# Adapter selection (stack-specific scripts)
# Options: none | node-ts | python-fastapi
stack_adapter: "none"

repo_conventions:
  - "<branching, naming, review, release conventions>"

environments:
  - name: "local"
    notes: "<how to run locally>"
  - name: "staging"
    notes: "<how staging works>"
  - name: "production"
    notes: "<how prod works>"

risk_flags:
  payments: false
  pii: false
  phi: false
  multi_tenant: false
  soc2: false
  other: []

