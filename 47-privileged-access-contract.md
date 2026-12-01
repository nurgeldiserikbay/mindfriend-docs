# 47. Privileged access contract
Draft normative supplement to 33,34,37. Separate user and admin databases; no shared runtime credentials.
| Principal | Allowed | Denied |
|---|---|---|
| migration | versioned DDL in deployment window | application traffic |
| user_runtime | owner-scoped CRUD via RLS | DDL, role changes, cross-owner reads |
| auth_service | scoped challenge/session functions | journal, observations, arbitrary owner context |
| export_worker | claim assigned export job, read authorized export projection | arbitrary owner queries, role changes |
| deletion_worker | claim terminal deletion job, purge bound owner | restoring account, unrelated owners |
| content_publisher | read approved revision and publish signed package | behavioral data |
| admin_runtime | admin DB actions under application RBAC | direct user DB connection |
| auditor | redacted append-only audit projection | audit mutation, sensitive payloads |

Implementation names (cloud service, `db/roles.sql`; C42). Group roles are NOLOGIN: `mf_user_runtime`, `mf_auth_service`, `mf_export_worker`, `mf_deletion_worker`, `mf_content_publisher`. SECURITY DEFINER function owners, never logins and never callers: `mf_fn_auth` (challenge, session, refresh), `mf_fn_export` (export request, token issue and redemption, export claim), `mf_fn_deletion` (deletion request, purge, restore replay). Logins, one per process: `mf_migrator`, `mf_api_user` (in `mf_user_runtime`), `mf_api_auth` (in `mf_auth_service`), `mf_worker_export` (in `mf_export_worker`), `mf_worker_deletion` (in `mf_deletion_worker`), `mf_catalog_import` (in `mf_content_publisher`). No role has BYPASSRLS; the migrator can set the function-owner roles but does not inherit them.
## Database enforcement
Use NOLOGIN group roles and separate login credentials per workload. Runtime roles NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS; never own tables. Revoke PUBLIC schema creation and function execution; grant only explicit schema usage and table/function privileges. FORCE RLS on owner-scoped tables where applicable. Transaction-local owner context set only after trusted authentication; custom GUC is not a defense against arbitrary SQL execution by a compromised runtime. Parameterized SQL, no user-controlled queries, rollback and clear context on pooled connection reuse.
Privileged functions use fixed trusted search_path, fully qualified names, non-login dedicated owner, explicit EXECUTE grants, bounded parameters, owner/job binding and audit. No dynamic SQL from user input. Do not grant broad BYPASSRLS. Where cross-owner worker access is necessary use narrowly scoped policies/functions and separate credentials, reviewed independently.
## Worker lifecycle
Claim jobs atomically with lease, owner binding and attempt ID; verify current consent/account state before data access and before delivery. Export only authorized fields, encrypted temporary artifact, one-time token; deletion wins over export. Deletion marks terminal state, revokes sessions, cancels jobs, records deletion ledger before purge; retries idempotent. Restore replays ledger before opening traffic. Content publisher receives immutable approved hash, not arbitrary SQL or user data.
## Verification
PRIV-01 runtime cannot create table; PRIV-02 runtime cannot change role; PRIV-03 cross-owner read/write denied; PRIV-04 pool context does not leak; PRIV-05 public cannot execute privileged function; PRIV-06 auth cannot read journal; PRIV-07 export wrong job owner denied; PRIV-08 expired lease denied; PRIV-09 deletion wins over export; PRIV-10 publisher cannot connect to user DB; PRIV-11 audit update/delete denied; PRIV-12 restore ledger prevents resurrection; PRIV-13 migration credential unavailable to runtime; PRIV-14 malicious search_path cannot redirect function.
Executable grants, job lease schema and function bodies remain implementation contract work; no tests executed here.
