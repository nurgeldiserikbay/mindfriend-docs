# Documentation completion gates

100% means implementation-ready specification, not clinical validation or release readiness. External approvals remain separately tracked. No gate is accepted merely because a file exists.

| Gate | Weight | Acceptance evidence | Status |
|---|---:|---|---|
| Product scope and requirements | 10 | Approved scope, roles, exclusions, traceability | Draft |
| Behavioral programs and content | 20 | Every MVP program has task catalog, entry/exit, adaptation, safety and source mapping | Draft |
| Scheduling and progress | 15 | Deterministic algorithms, edge cases, worked examples, test vectors | Draft |
| UX and accessibility | 10 | Interactive prototypes and all error/empty/offline states | Draft |
| Data and API | 15 | Validated OpenAPI, schema, migrations and sync contracts | Draft |
| Privacy and safety | 15 | Threat model, crisis flows, consent and deletion acceptance cases | Draft |
| Platform feasibility | 5 | Device spike plan and explicit capability fallback | Draft |
| Delivery and verification | 10 | Requirements-to-tests matrix, CI plan, deployment and rollback | Draft |

Score only accepted gates; draft coverage is not accepted readiness. Review status: draft → review → accepted; blocked is separate. Each acceptance records reviewer, date, commit and evidence. External clinical, legal and device validation must never be represented as completed without evidence.

## Sequence
1. Resolve scope and state-machine ambiguities.
2. Detail five MVP programs and exercises, with review status per item.
3. Specify scheduling, observations, progress and adaptation test vectors.
4. Formalize API and storage contracts.
5. Build interactive UX prototypes.
6. Complete safety, privacy, platform and release specifications.
7. Cross-check all requirement IDs against acceptance tests and audit unresolved decisions.

## External gates
Clinical reviewer, legal reviewer, store entitlement/policy review, real-device tests and pilot remain mandatory before relevant public features launch. Draft content may only be used in development with synthetic data. No clinical efficacy claims.

## Decision register
Proposed defaults pending owner approval: MindFriend working name, adults 18+, Android-first, five non-clinical programs, local-first, optional cloud/AI, no ads. No autonomous restriction changes. Record changes as ADRs.
