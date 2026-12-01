# 26. Storage and synchronization contract — draft
## Storage boundary
SQLite local source of truth for daily loop; PostgreSQL optional cloud replica. Journal local encrypted by default, separate consent for sync. Restriction enforcement state and credentials never synced. All IDs UUID, timestamps UTC, schedule dates local ISO date plus IANA zone. Every mutable row has revision >=1; immutable events have operation_id.
## Logical schema
| Table | Primary key | Required fields / constraints |
|---|---|---|
| account | id | status, created_at; deletion terminal |
| device | id | owner_id, revoked_at; unique owner/id |
| consent | owner_id,purpose,revision | decision, policy_version, recorded_at; append-only |
| goal | id | owner_id, metric, target nullable, revision, deleted_at |
| program_version | program_id,version,locale | content_hash, approval_status, expires_at; immutable after publish |
| enrollment | id | owner_id, program version FK, state, safety_hold, timezone, revision; partial unique active primary per owner |
| task_occurrence | id | enrollment_id, card_id, sequence, local_date, window nullable, revision; unique enrollment/card/sequence |
| task_event | id | owner_id, occurrence_id, operation_id, type, occurred_at, payload; unique owner/operation_id |
| observation | id | owner_id, metric, source, local_date, coverage, value nullable, scope_hash; missing requires null |
| check_in | id | owner_id, measure, value, local_date, revision |
| journal_entry | id | owner_id, ciphertext, key_version, revision, deleted_at, kind journal/task_artifact, occurrence_id nullable (54/22) |
| adaptation_proposal | id | enrollment_id, base_revision, patch, status, expires_at |
| restriction_rule_local | id | device_id, consent_revision, expiry, mode, revision |
| sync_change | owner_id,cursor | entity_type, entity_id, revision, tombstone |
| idempotency | owner_id,operation_id | payload_hash, result_ref, created_at |
| content_approval | id | content_hash, reviewer_id, locale, decision, expiry |
| audit_event | id | actor_id, action, target_id, timestamp; no sensitive payload |
## Integrity
Foreign keys must preserve owner boundary via composite owner/id or transactional owner checks. No cascade from published content to historical tasks. Deletion tombstones prevent resurrection; account deletion revokes sessions and sync. Local guest data is separate from account data; import requires explicit preview and consent. Corrections append events. Use transaction for event, projection and sync cursor. Concurrent writes with stale revision return conflict; no silent overwrite.
## Sync protocol
Client sends cursor, device_id, operation_id, entity, base_revision, patch. Server checks authentication, device revocation, current consent and tombstones before processing. Per-operation result accepted/duplicate/conflict/rejected; duplicate same hash returns original outcome; different hash rejected. Return ordered changes and next cursor; client commits changes and cursor atomically. Cursor expiry triggers full authorized snapshot, never resurrect deleted data. Journal conflicts preserve encrypted variants pending explicit choice. Consent revoke blocks new uploads immediately; queued data discarded for revoked purpose. Global blocker disable epoch local and never overwritten by sync.
## Migration and retention
Versioned forward migrations, synthetic fixture tests, backup/restore and interrupted migration tests. No destructive migration without explicit export/backup plan. Retention durations, tombstone expiry and backup purge require legal review; until approved do not launch cloud. Never retain raw journal in logs. SQL DDL and executable migrations remain separate deliverables.
## Tests
S01 cross-owner FK rejected; S02 duplicate event; S03 stale revision; S04 tombstone vs old device; S05 consent revoke vs queued upload; S06 interrupted cursor commit; S07 journal conflict; S08 guest import decline; S09 account deletion vs local guest; S10 migration interruption; S11 revoked device; S12 snapshot after expired cursor.
