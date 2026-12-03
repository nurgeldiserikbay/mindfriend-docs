# 34. Infrastructure and delivery
Draft. Local-first Flutter client; optional NestJS API, PostgreSQL, separate admin web origin. No Redis until justified. Separate development, staging and production accounts, databases, keys and email/store credentials. Never copy production behavioral data to lower environments.
## Deployment
Containerized API, managed PostgreSQL, TLS, private database networking, least-privilege runtime role, separate migration role, secret manager, signed content storage. Region and provider selection blocked by Kazakhstan residency/legal review. No production provider selected.
## CI/CD
PR: format, lint, typecheck, unit tests, contract lint, schema migration tests, dependency and secret scanning, synthetic integration tests, Flutter widget tests, accessibility smoke. Main: reproducible artifacts, SBOM, staging deploy, smoke and rollback rehearsal. Production: explicit approval, compatible migration, signed artifact, staged rollout, health verification. Never publish unreviewed psychological content with code.
## Operations
Readiness checks DB connectivity with bounded timeout; liveness independent of downstream services. Alerts on error rate, latency, failed backups and content signing failures; no journal, OTP or raw behavioral data in logs. Use correlation IDs, aggregate metrics and restricted log access.
## Backup and recovery
Proposed cloud RPO 24h, RTO 8h; encrypted daily backups, isolated credentials, quarterly restore drill. Restore into isolated environment; replay deletion ledger and consent revocations before serving traffic. The deletion ledger lives in a separate Postgres database (owner decision 2026-12-03, C68), with its own credentials and backups, append-only for the service. If ledger unavailable, block restored service pending reconciliation. Retention and region pending legal approval. Local data recovery cannot be guaranteed after device loss without opted-in backup.
## Acceptance
INF01 environment isolation; INF02 secret scan; INF03 migration rollback rehearsal; INF04 restore and deletion replay; INF05 no sensitive logs; INF06 failed deploy rollback; INF07 signing key rotation; INF08 outage local mode; INF09 bounded probes; INF10 production approval. No infrastructure provisioned.
