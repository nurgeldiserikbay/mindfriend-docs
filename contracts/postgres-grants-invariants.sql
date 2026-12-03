-- Run after postgres-grants-draft.sql as test database administrator.
BEGIN;
DO $checks$
BEGIN
 IF has_table_privilege('mf_user_runtime','journal_entry','DELETE') THEN RAISE EXCEPTION 'runtime delete granted'; END IF;
 IF has_table_privilege('mf_user_runtime','auth_session','SELECT') THEN RAISE EXCEPTION 'runtime session read granted'; END IF;
 IF has_table_privilege('mf_user_runtime','task_event','UPDATE') THEN RAISE EXCEPTION 'event mutation granted'; END IF;
 IF has_table_privilege('mf_user_runtime','audit_event','UPDATE') THEN RAISE EXCEPTION 'audit mutation granted'; END IF;
 IF has_table_privilege('mf_auth_service','journal_entry','SELECT') THEN RAISE EXCEPTION 'auth journal read granted'; END IF;
 IF has_table_privilege('mf_export_worker','journal_entry','SELECT') THEN RAISE EXCEPTION 'unscoped export granted'; END IF;
 IF has_table_privilege('mf_deletion_worker','account','DELETE') THEN RAISE EXCEPTION 'unscoped deletion granted'; END IF;
 IF has_schema_privilege('mf_user_runtime','public','CREATE') THEN RAISE EXCEPTION 'runtime schema creation granted'; END IF;
 IF NOT has_table_privilege('mf_user_runtime','task_event','INSERT') THEN RAISE EXCEPTION 'event append missing'; END IF;
 IF has_table_privilege('mf_user_runtime','enrollment_transition','UPDATE') THEN RAISE EXCEPTION 'transition mutation granted'; END IF;
 IF NOT has_table_privilege('mf_user_runtime','enrollment_transition','INSERT') THEN RAISE EXCEPTION 'transition append missing'; END IF;
 IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname LIKE 'mf_%' AND (rolsuper OR rolbypassrls OR rolcreaterole OR rolcreatedb)) THEN RAISE EXCEPTION 'privileged runtime role'; END IF;
 IF NOT has_column_privilege('mf_user_runtime','sync_owner_state','owner_id','UPDATE') THEN RAISE EXCEPTION 'feed lock privilege missing'; END IF;
 IF has_column_privilege('mf_user_runtime','sync_owner_state','retention_floor','UPDATE') THEN RAISE EXCEPTION 'runtime can advance retention floor'; END IF;
 IF has_table_privilege('mf_user_runtime','sync_owner_state','DELETE') THEN RAISE EXCEPTION 'runtime can delete feed state'; END IF;
 IF has_table_privilege('mf_user_runtime','pending_enrollment','SELECT') THEN RAISE EXCEPTION 'pending credential exposed'; END IF;
 IF has_table_privilege('mf_user_runtime','terms_acceptance','INSERT') THEN RAISE EXCEPTION 'unscoped terms acceptance'; END IF;
 IF has_table_privilege('mf_user_runtime','terms_acceptance','UPDATE') THEN RAISE EXCEPTION 'terms history mutable'; END IF;
 IF has_table_privilege('mf_user_runtime','sync_snapshot_item','SELECT') THEN RAISE EXCEPTION 'unscoped snapshot read'; END IF;
 IF has_table_privilege('mf_user_runtime','refresh_retry','SELECT,INSERT,UPDATE,DELETE') THEN RAISE EXCEPTION 'runtime retry access granted'; END IF;
 IF has_table_privilege('mf_auth_service','refresh_retry','SELECT,INSERT,UPDATE,DELETE') THEN RAISE EXCEPTION 'unscoped auth retry access granted'; END IF;
END $checks$;
ROLLBACK;

DO $cleanup_grants$
DECLARE role_name text;
BEGIN
 FOREACH role_name IN ARRAY ARRAY['mf_user_runtime','mf_auth_service','mf_export_worker','mf_deletion_worker'] LOOP
 IF has_table_privilege(role_name,'artifact_cleanup','SELECT,INSERT,UPDATE,DELETE,TRUNCATE') THEN
 RAISE EXCEPTION 'unscoped artifact cleanup access: %',role_name;
 END IF;
 END LOOP;
END $cleanup_grants$;
