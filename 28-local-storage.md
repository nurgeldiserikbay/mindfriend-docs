# 28. Local SQLite and offline contract
Status: normative draft; implementation and device validation pending.
## Local isolation
Separate encrypted database per guest/account workspace; random workspace UUID, key in OS keystore, no plaintext fallback. Account switch closes database and clears in-memory projections. Keys excluded from cloud backup. If key unavailable, offer recovery/export only where possible; never silently reset.
## Logical tables
| Table | Key | Required data |
|---|---|---|
| workspace | id | kind, account_id nullable, schema_version |
| enrollment | id | program/version/locale, state, safety_hold, timezone, revision |
| goal | id | metric, target nullable, revision |
| content_package | program/version/locale | hash, signature, approval expiry, revocation status |
| task_occurrence | id | enrollment_id, card_id, sequence, local_date, intended time, zone, offset, UTC window, revision |
| task_event | operation_id | occurrence_id, type, occurred_at, payload |
| observation | id | source, metric, scope_hash, local_date, coverage, nullable value |
| check_in | id | measure, value, local_date, revision |
| journal_entry | id | ciphertext, key_version, revision, kind (journal/task_artifact), occurrence_id nullable |
| proposal | id | enrollment_id, base_revision, patch, expiry, status |
| consent | purpose/revision | decision, policy_version, timestamp |
| restriction_rule | id | device_id, scope, consent_revision, expiry, mode, state |
| safety_control | singleton | disable_epoch, hold, hold_epoch, updated_at; authoritative hold (54) |
| safety_resource | package/country/id/locale | signed bundled crisis resources, never synced (55) |
| notification_job | id | occurrence_id, revision, scheduled_at, status |
| outbox | operation_id | entity, base_revision, payload, purpose, status |
| sync_state | singleton | cursor, account_id, last_success |
| tombstone | entity/id | revision, deleted_at |
| migration_history | version | checksum, applied_at |
## Constraints
Foreign keys enabled on every connection; unique enrollment/card/sequence; one active enrollment via partial unique index; observation missing iff value null; UTC timestamps integer milliseconds; local dates ISO text; boolean integer 0/1. Use transaction for task event, projection, notification intent and eligible outbox entry. Notification OS calls occur after commit; reconcile desired and actual state on restart. No enforcement state, safety control, credentials or raw device app list in outbox.
## Offline behavior
All five programs use approved cached content; expired/revoked package prevents new cards, not history or SOS. First launch without approved package offers neutral planning and safety resources only. Guest never creates network outbox. Sync disabled means no queued upload; grant does not retroactively upload without explicit selection. Revocation removes pending purpose-specific operations; in-flight requests checked server-side. Device time uncertain disables enforced restrictions. No background retry storm; bounded exponential backoff with jitter, manual retry, network-aware scheduling.
## Migration
Transactional forward migrations with checksum, foreign_key_check and integrity_check. Test upgrade from every supported release; interruption rolls back. On failure preserve database, offer safe read-only/export where possible; do not delete data automatically. Emergency restriction release remains independent of database availability. Database encryption library and OS key recovery strategy require platform spike.
## Acceptance
L01 airplane-mode onboarding; L02 task survives restart; L03 duplicate operation; L04 interrupted migration; L05 unavailable key; L06 account switch isolation; L07 no guest uploads; L08 revoked consent clears queue; L09 notification reconciliation; L10 expired content; L11 offline SOS; L12 emergency release with corrupt database; L13 clock rollback; L14 tombstone conflict; L15 export and local deletion; L16 no plaintext logs or backups.
## Remaining
Executable SQLite DDL, encryption dependency selection, backup policy, device tests and reconciliation with PostgreSQL/OpenAPI. This is a documentation contract, not a deployed schema.
