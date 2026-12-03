-- Reference grants for a fresh dedicated user database; run as migration administrator.
-- Login provisioning is external. Worker/auth groups intentionally receive no data access
-- until reviewed scoped functions exist. This is not a complete deployment migration.
BEGIN;
CREATE ROLE mf_user_runtime NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
CREATE ROLE mf_auth_service NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
CREATE ROLE mf_export_worker NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
CREATE ROLE mf_deletion_worker NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO mf_user_runtime;
GRANT SELECT ON program_version,program_card TO mf_user_runtime;
GRANT SELECT,INSERT,UPDATE ON goal,enrollment,task_occurrence,observation,check_in,journal_entry,journal_key,adaptation_proposal TO mf_user_runtime;
GRANT SELECT,INSERT ON task_event,enrollment_transition,consent,sync_change TO mf_user_runtime;
GRANT SELECT,INSERT,UPDATE ON idempotency TO mf_user_runtime;
-- Row locking requires UPDATE privilege; only a harmless self-assignment column is granted.
GRANT SELECT ON sync_owner_state TO mf_user_runtime;
GRANT UPDATE(owner_id) ON sync_owner_state TO mf_user_runtime;
-- RLS prevents changing owner_id to another owner; retention_floor is worker-only.
-- No DELETE, auth/session/token access, audit mutation, or role management.
-- Consent changes, content eligibility, task projection and change feed must be
-- transactional application operations; grants alone do not enforce business rules.
-- Before production, restrict catalog reads to approved content projection.
-- Auth, export, deletion and publication remain blocked pending scoped functions.
COMMIT;
