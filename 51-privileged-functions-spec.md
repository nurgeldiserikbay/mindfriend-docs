# 51. Privileged function specification
Normative draft supplement to 47 and 50. No general owner impersonation function. All interfaces below are internal database/service boundaries, not public HTTP endpoints.
| Function | Caller | Input | Result |
|---|---|---|---|
| auth_lookup_session | auth_service | keyed refresh digest, device ID | minimal session metadata or generic rejection |
| auth_rotate_session | auth_service | session ID, old/new digest, operation ID | atomic rotation or reuse revocation |
| claim_export | export_worker | worker ID | job ID, lease ID, expiry or none |
| read_export_page | export_worker | job ID, lease ID, opaque cursor | bounded authorized projection |
| finish_export | export_worker | job ID, lease ID, artifact reference | completed or rejected |
| claim_deletion | deletion_worker | worker ID | job ID, lease ID, expiry or none |
| purge_owner_batch | deletion_worker | job ID, lease ID, bounded cursor | count and next cursor |
| finish_deletion | deletion_worker | job ID, lease ID | verified completion or retry |
## Transaction rules
Auth lookup never returns email, journal or arbitrary owner records; validate device binding, account active, expiry and revocation. Rotation locks session, checks exact retry before reuse detection, revokes family on nonidentical reuse. No raw token stored.
Worker claims use row lock with SKIP LOCKED, unique lease ID, proposed 60-second lease and heartbeat; every operation checks lease and bound job owner. No caller-supplied owner ID. Stale worker cannot finish or read. Export rechecks account and consent on every page and before delivery; deletion cancels export and invalidates tokens. Artifact cleanup idempotent.
Deletion transaction marks account deleting, revokes sessions, writes minimal deletion ledger and durable job before acknowledgement. Purge in bounded batches with FK-safe order; preserve ledger independently of account FK. Finish only after all scoped data and artifact cleanup verified; backup expiry tracked separately. Never restore deleted account from backup.
## Security and acceptance
Dedicated non-login function owners, fixed trusted search_path, fully qualified names, explicit EXECUTE only, no PUBLIC access, no broad BYPASSRLS. Narrow RLS policies required for each function owner; runtime roles remain denied until implementation reviewed. Proposed lease duration subject to load testing.
PF-01 wrong device; PF-02 expired session; PF-03 refresh reuse; PF-04 concurrent claim; PF-05 stale lease; PF-06 wrong job; PF-07 revoked consent; PF-08 deletion cancels export; PF-09 retry purge; PF-10 ledger survives account purge; PF-11 no arbitrary owner input; PF-12 no PUBLIC execute.
Executable function bodies and integration tests remain pending; this document specifies behavior only.

## Persistence and recovery
Reference DDL adds export lease fields, deletion_job and deletion_ledger. Export remains pending while leased; claim requires pending status and absent/expired lease. Deletion claim transitions pending or expired running to running. Heartbeat extends only matching unexpired lease; terminal transition clears lease fields. Failed jobs require explicit retry policy, no infinite hot loop. Ledger UUID is pseudonymous personal data, access restricted, retention must cover backup expiry and legal review. Job and ledger survive account deletion; purge their records only after verified retention deadline. Tests PF-13 lease field consistency, PF-14 concurrent reclaim, PF-15 terminal lease clearance, PF-16 ledger retention. Executable functions and actual SQL execution still pending.

## Enrollment and snapshot boundaries
| Function | Caller | Input | Result |
|---|---|---|---|
| issue_pending_enrollment | auth_service | verified challenge ID, device ID, credential digest, encrypted normalized identity | pending credential metadata |
| accept_cloud_enrollment | auth_service | credential digest, device ID, accepted terms version, operation ID | new account/session metadata or generic rejection |
| create_sync_snapshot | user_runtime | authenticated device ID | snapshot ID and fixed cursor |
| read_sync_snapshot_page | user_runtime | authenticated device ID, verified page token | bounded page or reset required |

Issuance consumes the verified challenge atomically; no caller-supplied unverified identity is trusted. Enrollment serializes by normalized identity digest, then locks pending credential, validates expiry/device/current terms and deletion status, consumes credential, inserts account/device/feed state/terms/session in one transaction. No optional consent granted. Concurrent consumption cannot merge accounts. If exact response replay cannot be securely provided, require fresh verification; never persist plaintext bearer tokens. Snapshot operations derive owner from authenticated context, lock account then feed state, enforce consent revision, device status, expiry and page limit; no direct snapshot table grants. Snapshot quota must be decided before implementation. No new function EXECUTE grants until bodies and narrow RLS policies are reviewed.

PF-17 unverified challenge rejected; PF-18 concurrent credential consumption; PF-19 rollback leaves no partial account; PF-20 stale terms rejected; PF-21 deletion blocks pending enrollment; PF-22 cross-device snapshot token rejected; PF-23 consent revocation blocks next page; PF-24 snapshot cursor fixed across pages. These are acceptance requirements, not executed tests.

## Refresh rotation and replay transaction (normative design)
Treat each auth_session.id as one refresh family; rotation preserves that ID and absolute expiry. Keep consumed digests in refresh_token_history until family absolute expiry (subject to deletion policy). A history match is not authentication. Lookup current and historical digest using a narrow auth boundary, then lock account, device and session in that order and recheck status, device, expiry and digest under lock. All revocation paths use the same order. Wrong-device or unknown digest returns generic rejection without revoking an unrelated family. For a current digest, atomically record consumption, replace current digest, extend idle expiry only up to absolute expiry, and persist the bounded encrypted retry result if enabled. For a consumed digest on the bound device, return original result only if operation key, request digest and device match, retry window is live, session remains active and returned refresh digest is still current. Otherwise revoke family and commit revocation before returning 401; do not throw an exception that rolls back revocation. An exact retry after a subsequent successful rotation must never return obsolete credentials; reject and require fresh authentication. No retry cache may bypass deletion or device revocation.
Reference DDL currently lacks durable retry metadata and recent-auth timestamp; these are explicit implementation blockers, not implied by existing history table. If secure retry persistence is unavailable, disable token-result replay and require fresh verification after ambiguous transport failure; owner must approve this fallback. Never extend recent-auth timestamp on refresh. PF-25 concurrent same-token rotations; PF-26 changed operation key reuse commits revocation; PF-27 exact retry after later rotation; PF-28 logout racing refresh; PF-29 deletion racing refresh; PF-30 refresh cannot extend absolute expiry or recent-auth window; PF-31 wrong-device replay cannot revoke unrelated family. All are unexecuted acceptance scenarios.
