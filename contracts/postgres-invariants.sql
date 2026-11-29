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
 INSERT INTO observation(owner_id,id,metric,source,local_date,coverage,value,scope_hash,revision,timezone) VALUES ('00000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000001','screen_minutes','manual',current_date,'full',1,'scope',1,'UTC');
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

-- Goal registry parity with SQLite fixtures.
BEGIN;
INSERT INTO account(id,email,status) VALUES ('00000000-0000-0000-0000-000000000001','a@example.invalid','active');
DO $$
DECLARE r record; accepted boolean;
BEGIN
 FOR r IN SELECT * FROM (VALUES ('screen_minutes',0::numeric,true),('screen_minutes',1440,true),('screen_minutes',1441,false),('screen_minutes',-1,false),('tasks_started',1000,true),('tasks_started',1001,false),('focus_intervals',1.5,false),('routine_events',NULL,true),('unknown',NULL,false)) AS v(metric,target,expected) LOOP
  accepted := true;
  BEGIN
   INSERT INTO goal(owner_id,id,metric,target,revision) VALUES ('00000000-0000-0000-0000-000000000001',gen_random_uuid(),r.metric,r.target,1);
  EXCEPTION WHEN check_violation THEN accepted := false;
  END;
  IF accepted IS DISTINCT FROM r.expected THEN RAISE EXCEPTION 'goal fixture failed: % %',r.metric,r.target; END IF;
 END LOOP;
END $$;
ROLLBACK;

-- Observation parity with SQLite (numeric type errors are handled at API boundary).
BEGIN;
INSERT INTO account(id,email,status) VALUES ('00000000-0000-0000-0000-000000000001','a@example.invalid','active');
DO $obs$
DECLARE r record; accepted boolean;
BEGIN
 FOR r IN SELECT * FROM (VALUES
 ('screen_minutes','os','full',0::numeric,true),
 ('screen_minutes','os','missing',NULL,true),
 ('screen_minutes','os','missing',0,false),
 ('screen_minutes','manual','full',-1,false),
 ('tasks_started','manual','full',1.5,false),
 ('tasks_started','os','full',1,false),
 ('tasks_started','manual','full',1001,false),
 ('tasks_started','manual','full',3,true)
 ) AS v(metric,source,coverage,value,expected) LOOP
  accepted := true;
  BEGIN
   INSERT INTO observation(owner_id,id,metric,source,coverage,value,local_date,scope_hash,revision,timezone)
   VALUES ('00000000-0000-0000-0000-000000000001',gen_random_uuid(),r.metric,r.source,r.coverage,r.value,current_date,'scope',1,'UTC');
  EXCEPTION WHEN check_violation THEN accepted := false;
  END;
  IF accepted IS DISTINCT FROM r.expected THEN RAISE EXCEPTION 'observation fixture failed: %',r; END IF;
 END LOOP;
END $obs$;
ROLLBACK;
