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
| C24 | Plan settings (stage, task cap 0–3, availability window, quiet hours, start and baseline dates, plan revision) and lifecycle transitions have no shared entity | front stores them in app-only `enrollment_plan` and `enrollment_transition` (migration V2); OpenAPI/PostgreSQL alignment pending before S4 sync |
| C25 | Resume target after pause (doc 20 "resume to prior state") not stored | front adds `enrollment_plan.paused_from` (migration V3); contract alignment pending |
| C26 | 52 lists two P05 check-ins (`perceived_tension`, `perceived_functioning`); catalog field `check_in_measure` holds one | front asks only `perceived_tension`; catalog/schema decision pending |
| C27 | Proposal expiry and review "adequate coverage" thresholds unspecified (44) | front uses 7-day expiry and "≥1 check-in or ≥1 ended task in 7 days"; owner decision pending |
| C28 | Manual observation scope hash for P01 `screen_minutes` undefined without app selection | front uses `manual:<metric>`; to be revisited with restriction scope (25) |
## Closure
Each finding requires linked changed files, positive and negative tests, reviewer and commit. SQL edits alone do not count as executed tests. No production data or deployment. Clinical, legal and device approvals remain independent gates.

## Verified contract evidence
[CI run 46295886645](https://github.com/nurgeldiserikbay/mindfriend-docs/actions/runs/46295886645), commit d02ab1d991492b1c159b9f347d60869a1153665d: contracts and mockups passed. C01–C04 DDL parses; migrations and DST behavior remain untested. C05 PostgreSQL paused-slot negative fixture passed. C12 draft grant assertions and limited cross-owner fixtures passed, not full authorization coverage. Eight shared numeric observation fixtures pass in both stores; SQLite additionally rejects nonnumeric text. API request validation and PostgreSQL nonfinite numeric handling remain separate review items. No finding formally closed without reviewer acceptance.
