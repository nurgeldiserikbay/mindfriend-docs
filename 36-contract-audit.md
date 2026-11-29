# 36. Cross-contract audit
Status: partial review, not release approval. Reviewed 26-storage-contract, 28-local-storage, both SQL drafts and current API shape.
| ID | Finding | Status / closure |
|---|---|---|
| C01 | Observation revision missing in both SQL drafts | corrected in DDL; migration test pending |
| C02 | PostgreSQL schedule lacks intended time, zone, offset | corrected in DDL; DST tests pending |
| C03 | SQLite workspace schema_version missing | corrected in DDL |
| C04 | Local restriction revision missing | corrected in DDL |
| C05 | Paused enrollment could coexist with another primary | proposed reserve slot in both DDLs; owner approval and engine/API alignment pending |
| C06 | API sync permits fewer entities than outbox | partial: goal and encrypted journal added to API; outbox routing specified in 46; offline task creation and snapshot API added in 0.10; execution and retention pending |
| C07 | Sync remote payload not discriminated by entity/tombstone | corrected in API: discriminated entity/tombstone union; negative fixtures pending |
| C08 | Account export job lacks retrieval endpoint | partial: status and token issuance defined; PostgreSQL job/token storage added; redemption endpoint added; atomic consumption and worker tests pending |
| C09 | Content card FK missing | partial: PostgreSQL composite card/enrollment FK added; SQLite composite FK also added; immutability enforcement and execution tests pending |
| C10 | Auth session lacks idle/absolute distinction | partial: PostgreSQL idle/absolute expiry fields added; API expiry fields added; rotation transaction and tests pending |
| C11 | Admin storage and MFA lifecycle incomplete | partial: separate admin DDL and WebAuthn lifecycle specified; login/step-up/logout API aligned; factor registration/recovery API and DDL added; grants and tests pending |
| C12 | SQL role grants and privileged RLS paths incomplete | partial: privileged role boundaries specified; executable grants/functions and runtime tests pending |
| C13 | API expectedVersion vs response revision | corrected in API: expectedVersion equals current revision; tests pending |
| C14 | Import preview has no selected payload transfer | partial: bounded payload and transactional protocol defined; staging and provenance DDL added; task enrollment reference added; purge lifecycle and full dependency validation pending |
| C15 | Task event projection not formalized in DDL | partial: transition/fold rules specified; event sequence and projection DDL added in both stores; late confirmation API added; transaction tests pending |
| C16 | Safety hold lifecycle absent from API/storage | partial: explicit endpoints, epoch and transaction rules added; dedicated sync routing specified in 46; durable queue schema and execution tests pending |
| C17 | Personalization proposal patch and rationale absent | partial: typed API patch added; persistence and action consistency validation pending |
## Closure
Each finding requires linked changed files, positive and negative tests, reviewer and commit. SQL edits alone do not count as executed tests. No production data or deployment. Clinical, legal and device approvals remain independent gates.
