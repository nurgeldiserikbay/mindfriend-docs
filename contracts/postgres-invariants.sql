-- Run only in disposable contract database after postgres-draft.sql.
BEGIN;
INSERT INTO account(id,email,status) VALUES ('00000000-0000-0000-0000-000000000001','a@example.invalid','active'),('00000000-0000-0000-0000-000000000002','b@example.invalid','active');
INSERT INTO program_version VALUES ('p','1','ru','hash','approved',now()+interval '1 day');
INSERT INTO program_card VALUES ('p','1','ru','c','hash');
CREATE ROLE contract_runtime NOLOGIN;
GRANT USAGE ON SCHEMA public TO contract_runtime;
GRANT SELECT,INSERT ON enrollment,observation TO contract_runtime;
SET LOCAL ROLE contract_runtime;
SELECT set_config('app.owner_id','00000000-0000-0000-0000-000000000001',true);
INSERT INTO enrollment(owner_id,id,program_id,version,locale,state,timezone,revision) VALUES ('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','p','1','ru','paused','UTC',1);
DO $$ BEGIN
 BEGIN
 INSERT INTO enrollment(owner_id,id,program_id,version,locale,state,timezone,revision) VALUES ('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000002','p','1','ru','active','UTC',1);
 RAISE EXCEPTION 'paused slot invariant failed';
 EXCEPTION WHEN unique_violation THEN NULL; END;
 BEGIN
 INSERT INTO observation(owner_id,id,metric,source,local_date,coverage,value,scope_hash,revision) VALUES ('00000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000001','minutes','manual',current_date,'full',1,'scope',1);
 RAISE EXCEPTION 'cross-owner write allowed';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
SELECT set_config('app.owner_id','00000000-0000-0000-0000-000000000002',true);
DO $$ BEGIN IF EXISTS(SELECT 1 FROM enrollment) THEN RAISE EXCEPTION 'cross-owner read allowed'; END IF; END $$;
RESET ROLE;
ROLLBACK;

-- Deletion job lease invariants, isolated from owner fixtures.
BEGIN;
DO $$
BEGIN
  BEGIN
    INSERT INTO deletion_job(id,owner_id,status,created_at) VALUES(gen_random_uuid(),gen_random_uuid(),'running',now());
    RAISE EXCEPTION 'running deletion without lease accepted';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  BEGIN
    INSERT INTO deletion_job(id,owner_id,status,created_at,completed_at,lease_id,lease_until,worker_id)
    VALUES(gen_random_uuid(),gen_random_uuid(),'completed',now(),now(),gen_random_uuid(),now()+interval '1 minute',gen_random_uuid());
    RAISE EXCEPTION 'completed deletion with lease accepted';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  INSERT INTO deletion_job(id,owner_id,status,created_at,lease_id,lease_until,worker_id)
  VALUES(gen_random_uuid(),gen_random_uuid(),'running',now(),gen_random_uuid(),now()+interval '1 minute',gen_random_uuid());
END $$;
ROLLBACK;
