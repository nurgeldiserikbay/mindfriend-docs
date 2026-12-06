# 36. Cross-contract audit
Status: partial review, not release approval. Reviewed 26-storage-contract, 28-local-storage, both SQL drafts and current API shape.
| ID | Finding | Status / closure |
|---|---|---|
| C01 | Observation revision missing in both SQL drafts | corrected in DDL; migration test pending |
| C02 | PostgreSQL schedule lacks intended time, zone, offset | corrected in DDL; DST tests pending |
| C03 | SQLite workspace schema_version missing | corrected in DDL |
| C04 | Local restriction revision missing | corrected in DDL |
| C05 | Paused enrollment could coexist with another primary | reserve slot in both DDLs; PostgreSQL negative fixture passed; owner approval and engine/API alignment pending |
| C06 | API sync permits fewer entities than outbox | partial: goal and encrypted journal added to API; outbox routing specified in 46; offline task creation and snapshot API added in 0.10; execution and retention pending |
| C07 | Sync remote payload not discriminated by entity/tombstone | corrected in API: discriminated entity/tombstone union; negative fixtures pending |
| C08 | Account export job lacks retrieval endpoint | partial: status and token issuance defined; PostgreSQL job/token storage added; redemption endpoint added; atomic consumption and worker tests pending |
| C09 | Content card FK missing | partial: PostgreSQL composite card/enrollment FK added; SQLite composite FK also added; immutability enforcement and execution tests pending |
| C10 | Auth session lacks idle/absolute distinction | partial: PostgreSQL idle/absolute expiry fields added; API expiry fields added; rotation transaction and tests pending |
| C11 | Admin storage and MFA lifecycle incomplete | partial: separate admin DDL and WebAuthn lifecycle specified; login/step-up/logout API aligned; factor registration/recovery API and DDL added; grants and tests pending |
| C12 | SQL role grants and privileged RLS paths incomplete | partial: privileged role boundaries and draft grants specified; grant invariants passed in CI; scoped executable functions and runtime transaction tests pending |
| C13 | API expectedVersion vs response revision | corrected in API: expectedVersion equals current revision; tests pending |
| C14 | Import preview has no selected payload transfer | partial: bounded payload and transactional protocol defined; staging and provenance DDL added; task enrollment reference added; purge lifecycle and full dependency validation pending |
| C15 | Task event projection not formalized in DDL | partial: transition/fold rules specified; event sequence and projection DDL added in both stores; late confirmation API added; transaction tests pending |
| C16 | Safety hold lifecycle absent from API/storage | partial: explicit endpoints, epoch and transaction rules added; dedicated sync routing specified in 46; durable queue schema and execution tests pending |
| C17 | Personalization proposal patch and rationale absent | partial: typed API patch added; persistence and action consistency validation pending |
| C18 | Explicit danger signal undefined | specified in 54 (SIG-A/B); owner/clinical approval and UI copy pending |
| C19 | Safety hold had two sources of truth; no hold without enrollment | specified in 54; SQLite `safety_control.hold_epoch` added; transaction tests pending |
| C20 | Completion artifacts could store free text unencrypted in task_event | specified in 22; SQLite `journal_entry.kind/occurrence_id` + fixtures added; PostgreSQL and `JournalSync` alignment pending |
| C21 | Weekly review burden/wellbeing absent from contracts | `perceived_burden`, `wellbeing_change` added to OpenAPI, SQLite, PostgreSQL; fixtures added; mapping in 54 |
| C22 | No storage for offline crisis resources | specified in 55; SQLite `safety_resource` + fixtures added; verified contacts pending |
| C23 | Restriction `reminder` mode undefined | defined in 25 as schedule-only local notification |
| C24 | Plan settings (stage, task cap 0–3, availability window, quiet hours, start and baseline dates, plan revision) and lifecycle transitions have no shared entity | owner decision 2026-12-03: plan shares the enrollment row and revision; device builds plan and tasks offline, server validates. Aligned in API 0.15 (`EnrollmentPlan`, `EnrollmentSync`, `EnrollmentTransition`, sync kinds `enrollment`, `enrollmentTransition`) and PostgreSQL appendix; implemented in back [#8](https://github.com/nurgeldiserikbay/mindfriend-back/pull/8) (migration 0010) and front [#16](https://github.com/nurgeldiserikbay/mindfriend-front/pull/16) (SQLite V8); two-device e2e passed 2026-12-03 |
| C25 | Resume target after pause (doc 20 "resume to prior state") not stored | front migration V3 `paused_from`; back 0008; PostgreSQL draft aligned (docs #5); `EnrollmentView` still omits it |
| C26 | 52 lists two P05 check-ins (`perceived_tension`, `perceived_functioning`); catalog field `check_in_measure` holds one | front asks only `perceived_tension`; catalog/schema decision pending |
| C27 | Proposal expiry and review "adequate coverage" thresholds unspecified (44) | front uses 7-day expiry and "≥1 check-in or ≥1 ended task in 7 days"; owner decision pending |
| C28 | Manual observation scope hash for P01 `screen_minutes` undefined without app selection | front uses `manual:<metric>`; to be revisited with restriction scope (25) |
| C29 | `restriction_rule` has no schedule, time zone or end-reminder choice | front [#9](https://github.com/nurgeldiserikbay/mindfriend-front/pull/9) migration V5 `restriction_rule.schedule` + `rule_reminder_job`; shared contract alignment pending |
| C30 | `account.email` stored in plaintext | back [#1](https://github.com/nurgeldiserikbay/mindfriend-back/pull/1) `email_digest` + `email_ciphertext`; aligned in `contracts/` (docs #5) |
| C31 | `auth_challenge` lacks e-mail ciphertext and creation time for delivery and cooldown | back #1; aligned in `contracts/` (docs #5) |
| C32 | Exact retry of challenge/verify/enroll (AUTH-24..27) has no storage; draft covered refresh only | back #1 `auth_replay`; aligned in `contracts/` (docs #5) |
| C33 | Access token format unspecified (27) | back #1 uses HS256 with `sub`, `sid`, `did`, 10 min; owner/ADR acceptance pending |
| C34 | `consent` has no stable id for Ack and change feed | back [#2](https://github.com/nurgeldiserikbay/mindfriend-back/pull/2) `id`; `Ack` already carried it; PostgreSQL draft aligned in `contracts/` (docs #5) |
| C35 | No delete operation for observation, check-in, goal, journal; tombstones only from account deletion | open: needs API decision |
| C36 | Batch `Idempotency-Key` on `/sync` redundant with per-operation ids | back #2 validates the header only; OpenAPI `/sync` description aligned in `contracts/` (docs #5) |
| C37 | Import commit returns only `Success`; client cannot learn server ids | back [#3](https://github.com/nurgeldiserikbay/mindfriend-back/pull/3) keeps local ids when free, provenance stores the mapping, ids reach the client through the feed; aligned in `contracts/` (docs #5) |
| C38 | Enrollment import records need `timezone`, `locale` absent from `EnrollmentView` | back #3 record-level `timezone`, `locale`; aligned in `contracts/` (docs #5) |
| C39 | `export_job` lacks consent revisions, artifact digest/size, completion, failure, idempotency digest | back [#4](https://github.com/nurgeldiserikbay/mindfriend-back/pull/4) migration 0006; aligned in `contracts/` (docs #5) |
| C40 | `export_token` lacks session, device, key and request digests and sealed issuance result for replay | back #4; aligned in `contracts/` (docs #5) |
| C41 | `artifact_cleanup` lacks job id and upload deadline; `deletion_job` lacks request key digest | back #4; aligned in `contracts/` (docs #5) |
| C42 | Export/deletion function owners and worker logins not named in 47 | back #4 `mf_fn_export`, `mf_fn_deletion`, two worker logins; recorded in 47 (docs #5) |
| C43 | `recovery_state` (generation, ledger watermark) absent from reference DDL | back [#5](https://github.com/nurgeldiserikbay/mindfriend-back/pull/5) migration 0007; aligned in `contracts/` (docs #5) |
| C44 | Server pause/stop/hold do not specify task occurrence cancellation (23) | back [#6](https://github.com/nurgeldiserikbay/mindfriend-back/pull/6): no cascade, client syncs its own events; owner decision pending |
| C45 | Offline client cannot name an unseen event when correcting it | back #6 `task_event.id = operation_id`; aligned in `contracts/` (docs #5) |
| C46 | `POST /admins` and `GET /auth/session` absent from admin OpenAPI 0.3 | admin [#1](https://github.com/nurgeldiserikbay/mindfriend-admin/pull/1); aligned in `contracts/` (docs #5) |
| C47 | `admin_challenge.admin_id` must be nullable (no e-mail enumeration) and needs `session_id`, `created_at` | admin #1; aligned in `contracts/` (docs #5) |
| C48 | `admin_session` lacks CSRF digest; `admin_identity` lacks `suspended_at`, `created_by` | admin #1; aligned in `contracts/` (docs #5) |
| C49 | Bootstrap needs a proposer-less `bootstrap` purpose and a `bootstrap_state` record (AF-14) | admin #1; aligned in `contracts/` (docs #5) |
| C50 | `admin_factor.credential_id` stored as WebAuthn base64url text, plus `transports` | admin #1; aligned in `contracts/` (docs #5) |
| C51 | `admin_audit` has no reason code for denied attempts | admin #1; aligned in `contracts/` (docs #5) |
| C52 | `GET /drafts/{id}`, `GET /admins`, `POST /admins/{id}/suspend` absent from admin OpenAPI 0.3 | admin [#2](https://github.com/nurgeldiserikbay/mindfriend-admin/pull/2); aligned in `contracts/` (docs #5) |
| C53 | Reviewer qualification per review type and locale has no table or API (31) | admin #2 `reviewer_qualification`; aligned in `contracts/` (docs #5); doc 31 text pending |
| C54 | Restoring a suspended admin needs a dual-control operation | open: not built |
| C55 | Support ticket intake from the user API unspecified; no ticket table in reference DDL | admin #2 tables only; intake API decision pending |
| C56 | Draft content is title + card ids; no admin schema for card bodies or the safety resource directory (A10, ADM11) | cards decided 2026-12-03: fixed per-locale fields as in the app catalog (`CardBody`, admin-openapi 0.6.0-draft, doc 29 Card bodies), admin #6; safety resource directory built 2026-12-06 (admin #8, ADR-31): doc 55 rows, clinical + per-locale review, independent publish, carried in the signed release as `safetyDirectory`, ADM11 blocks publish/reissue on expired approved rows; admin-openapi 0.7.0-draft |
| C57 | `GET /audit` `actorId` must be nullable (failed logins) | admin #2; aligned in `contracts/` (docs #5) |
| C58 | `revision_review` FK cannot coexist with in-place revision bumps | admin #2 stores revision + hash per review; aligned in `contracts/` (docs #5) |
| C59 | Signed catalog release format, sequence, key id and client `catalog_state` not in contracts | admin [#3](https://github.com/nurgeldiserikbay/mindfriend-admin/pull/3), back #7, front #10/#15; release table and `GET /catalog` aligned in `contracts/` (docs #5); key management built 2026-12-06 (ADR-30: offline detached signing, keyring, rotation, revocation; admin #7, back #14, front #21); key custody chosen by owner 2026-12-06 (offline encrypted file); pinned production keys wait for the key ceremony |
| C60 | Catalog carries card ids but no card bodies; card instruction endpoint needs a body format (C56) | signed release packages carry `cards` (openapi 0.19.0-draft); back #12 validates them on import, front #20 validates them; installing remote texts in the app waits for pinned production keys (INF07) |
| C61 | `program_version` needs `title` and the catalog sequence that set it | back #7 migration 0009; aligned in `contracts/` (docs #5) |
| C62 | No endpoint lists pending role, invitation or recovery proposals; ids passed out of band | decided 2026-12-03: `GET /approvals` lists what the caller may approve (not own, not about self, no credentials); admin-openapi 0.5.0-draft; admin #5 |
| C63 | No endpoint returns an existing session's CSRF token, so reload means a new sign-in | admin #4: intended under 37 (no tokens in browser storage); recorded in 37 (docs #5) |
| C64 | `POST /enrollments` and `taskCreate` are in the contract but not in the cloud service, so enrollments and tasks cannot reach an account and safety-hold dispatch has nothing to address | contract settled with C24: `taskCreate` natural key enrollment+card+sequence, first id wins, the loser gets `conflict` with `code` natural_key_taken and `canonicalId`; refused while held (`safety_hold_active`) or terminal. `SyncResult` gains `code`. Implemented in back #8 and front #16 with hold dispatch before the batch; e2e passed 2026-12-03. Not expressible yet, kept on the device: reschedule without a time, correction with no earlier final event (see C69) |
| C65 | Recent authentication (export, deletion, session revoke) has no step-up endpoint on the user API | decided 2026-12-03: `POST /auth/step-up/challenge` + `/auth/step-up/verify`, e-mail code to the own account renews `recent_auth_at` of the same session; openapi 0.18.0-draft, back #11, front #19 |
| C66 | Journal sync across devices needs a shared journal key scheme | owner decision 2026-12-03 (ADR-29): passphrase-wrapped account journal key, `/journal-key`, `journalDelete`, `DELETE /journal`; openapi 0.17.0-draft, see 46 Journal sync |
| C67 | Client-only tables: `sync_shadow` (SQLite V7) and the account binding of a local workspace are not in the SQLite draft | aligned 2026-12-03: `contracts/sqlite-draft.sql` equals the app schema after migration V9 (outbox kinds, restriction schedule, plan, transitions, safety operations, rule reminders, sync_shadow, journal sync tables); binding is `workspace.account_id` |
| C68 | Deletion ledger must exist before traffic; absence is treated as loss and deletion returns 503 | owner decision 2026-12-03: separate append-only Postgres database (writer role SELECT/INSERT only, triggers refuse UPDATE/DELETE/TRUNCATE, hash chain verified before each append); back #13 with `ledger:migrate` as a deployment step; recorded in 34 and 53. Pruning after retain_until built 2026-12-06 (back #15): chained checkpoint, pruner role, restore gate refuses older backups |
| C69 | `TaskEvent` `rescheduled` requires a window, but the device can reschedule an unscheduled task (date only); such events and their effect stay local | owner decision 2026-12-03: the server accepts a date-only reschedule (localDate and timezone, window both null) and clears the window; openapi 0.16.0-draft, see 46 C69 |
## Closure
Each finding requires linked changed files, positive and negative tests, reviewer and commit. SQL edits alone do not count as executed tests. No production data or deployment. Clinical, legal and device approvals remain independent gates.

## Verified contract evidence
[CI run 46295886645](https://github.com/nurgeldiserikbay/mindfriend-docs/actions/runs/46295886645), commit d02ab1d991492b1c159b9f347d60869a1153665d: contracts and mockups passed. C01–C04 DDL parses; migrations and DST behavior remain untested. C05 PostgreSQL paused-slot negative fixture passed. C12 draft grant assertions and limited cross-owner fixtures passed, not full authorization coverage. Eight shared numeric observation fixtures pass in both stores; SQLite additionally rejects nonnumeric text. API request validation and PostgreSQL nonfinite numeric handling remain separate review items. No finding formally closed without reviewer acceptance.
