# 49. Final audit — initial evidence
2026-11-29. Structural checks executed against retrieved main contracts: JSON parsing, local reference resolution, operation ID uniqueness and required path parameter presence.
| Contract | Operations | Schemas | Structural result |
|---|---:|---:|---|
| User OpenAPI | 30 | 47 | pass |
| Admin OpenAPI | 28 | 26 | pass |
Full OpenAPI validator, SQLite execution, PostgreSQL execution and negative fixtures not confirmed. GitHub connector only exposes PR-triggered commit workflow runs; push CI status not established.
Mobile prototype static inspection: unified restriction disable actions; browser execution and accessibility audit pending. Screen maps contain placeholders.
Remaining blockers: semantic traceability verification, SQL privileges and worker leases, sync snapshot retention and hold queue, owner ADR acceptance, clinical/legal/locale/device review. No formal gate accepted by this audit. Do not claim 100% readiness.

## Subsequent remediation
Offline task and hold queue DDL added; retention defaults in 50; conservative grants and ten negative fixtures added to CI; privileged interfaces and lease rules in 51. These changes address specification gaps, not execution evidence. Remaining: executable scoped functions, job persistence, full CI, semantic traceability, browser validation and owner/external approvals.

## Structural recheck — 2026-11-29
Fetched current user OpenAPI 0.11.0-draft and admin 0.3.0-draft; parsed both JSON documents, resolved 582 internal reference occurrences, checked uniqueness of 58 operation IDs within their respective contracts and required path parameter declarations. User: 30 operations, 49 schemas, 314 refs; admin: 28 operations, 26 schemas, 268 refs. No errors in these checks. Full OpenAPI validator, SQL execution and browser checks remain unconfirmed. Eight SQLite observation fixtures are now in CI; no CI pass inferred from their presence.
