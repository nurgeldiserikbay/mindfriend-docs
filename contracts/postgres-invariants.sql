-- Run only in disposable contract database after postgres-draft.sql.
BEGIN;
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active'),('00000000-0000-0000-0000-000000000002',decode(md5('b@example.invalid'),'hex'),decode('00','hex'),'active');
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
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active');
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
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active');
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

-- Refresh retry storage constraints, not execution of rotation functions.
BEGIN;
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active');
INSERT INTO device(owner_id,id) VALUES ('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001');
DO $retry$
DECLARE o uuid := '00000000-0000-0000-0000-000000000001'; d uuid := '10000000-0000-0000-0000-000000000001'; s uuid := gen_random_uuid(); t uuid := gen_random_uuid(); n timestamptz := now();
BEGIN
 INSERT INTO auth_session(owner_id,id,device_id,refresh_digest,issued_at,recent_auth_at,idle_expires_at,absolute_expires_at)
 VALUES(o,s,d,decode('01','hex'),n,n,n+interval '1 day',n+interval '2 days'),(o,t,d,decode('02','hex'),n,n,n+interval '1 day',n+interval '2 days');
 INSERT INTO refresh_token_history(digest,owner_id,session_id,issued_at,consumed_at) VALUES(decode('03','hex'),o,s,n,n);
 BEGIN
 INSERT INTO refresh_retry VALUES(o,t,decode('04','hex'),decode('05','hex'),decode('03','hex'),decode('02','hex'),decode('06','hex'),1,n,n+interval '30 seconds');
 RAISE EXCEPTION 'cross-session retry accepted';
 EXCEPTION WHEN foreign_key_violation THEN NULL; END;
 BEGIN
 INSERT INTO refresh_retry VALUES(o,s,decode('04','hex'),decode('05','hex'),decode('03','hex'),decode('01','hex'),decode('06','hex'),1,n,n+interval '31 seconds');
 RAISE EXCEPTION 'excessive retry lifetime accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
 UPDATE auth_session SET recent_auth_at=n+interval '2 days' WHERE owner_id=o AND id=s;
 RAISE EXCEPTION 'invalid recent auth timestamp accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO refresh_retry VALUES(o,s,decode('04','hex'),decode('05','hex'),decode('03','hex'),decode('01','hex'),decode('06','hex'),1,n,n+interval '30 seconds');
 DELETE FROM refresh_token_history WHERE digest=decode('03','hex');
 IF EXISTS(SELECT 1 FROM refresh_retry WHERE owner_id=o AND session_id=s) THEN RAISE EXCEPTION 'retry cascade failed'; END IF;
END $retry$;
ROLLBACK;

-- Snapshot projection allowlist and payload shape.
BEGIN;
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active');
INSERT INTO device(owner_id,id) VALUES ('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001');
DO $snapshot$
DECLARE o uuid := '00000000-0000-0000-0000-000000000001'; s uuid := gen_random_uuid(); k text; i bigint := 0;
BEGIN
 INSERT INTO sync_snapshot(owner_id,id,device_id,consent_revision,snapshot_cursor,expires_at) VALUES(o,s,'10000000-0000-0000-0000-000000000001',1,0,now()+interval '15 minutes');
 FOREACH k IN ARRAY ARRAY['enrollment','task','observation','checkIn','consent','goal','journalEntry'] LOOP
 i := i+1;
 INSERT INTO sync_snapshot_item VALUES(o,s,i,k,gen_random_uuid(),1,false,'{}');
 END LOOP;
 FOREACH k IN ARRAY ARRAY['restriction','auth_session','unknown'] LOOP
 BEGIN
 INSERT INTO sync_snapshot_item VALUES(o,s,8,k,gen_random_uuid(),1,false,'{}');
 RAISE EXCEPTION 'forbidden snapshot kind accepted: %',k;
 EXCEPTION WHEN check_violation THEN NULL; END;
 END LOOP;
 BEGIN
 INSERT INTO sync_snapshot_item VALUES(o,s,8,'goal',gen_random_uuid(),1,true,'{}');
 RAISE EXCEPTION 'tombstone payload accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 DELETE FROM sync_snapshot WHERE owner_id=o AND id=s;
 IF EXISTS(SELECT 1 FROM sync_snapshot_item WHERE owner_id=o AND snapshot_id=s) THEN RAISE EXCEPTION 'snapshot cascade failed'; END IF;
END $snapshot$;
ROLLBACK;

BEGIN;
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active');
DO $feed$
DECLARE o uuid := '00000000-0000-0000-0000-000000000001'; k text;
BEGIN
 FOREACH k IN ARRAY ARRAY['enrollment','task','observation','checkIn','consent','goal','journalEntry'] LOOP
 INSERT INTO sync_change(owner_id,entity_type,entity_id,revision) VALUES(o,k,gen_random_uuid(),1);
 END LOOP;
 FOREACH k IN ARRAY ARRAY['restriction','auth_session','unknown'] LOOP
 BEGIN
 INSERT INTO sync_change(owner_id,entity_type,entity_id,revision) VALUES(o,k,gen_random_uuid(),1);
 RAISE EXCEPTION 'forbidden feed kind accepted: %',k;
 EXCEPTION WHEN check_violation THEN NULL; END;
 END LOOP;
END $feed$;
ROLLBACK;

BEGIN;
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active');
DO $export$
DECLARE o uuid := '00000000-0000-0000-0000-000000000001'; j uuid := gen_random_uuid(); n timestamptz := now();
BEGIN
 BEGIN
 INSERT INTO export_job(owner_id,id,status,created_at,expires_at) VALUES(o,j,'pending',n,n+interval '25 hours');
 RAISE EXCEPTION 'excessive artifact lifetime accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO export_job(owner_id,id,status,created_at,expires_at,object_key,artifact_digest,artifact_size,completed_at) VALUES(o,j,'completed',n,n+interval '24 hours','fixture',decode('05','hex'),1,n);
 BEGIN
 INSERT INTO export_token(digest,owner_id,job_id,session_id,device_id,key_digest,request_digest,result_ciphertext,created_at,expires_at) VALUES(decode('01','hex'),o,j,gen_random_uuid(),gen_random_uuid(),decode('02','hex'),decode('03','hex'),decode('04','hex'),n,n+interval '301 seconds');
 RAISE EXCEPTION 'excessive token lifetime accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO export_token(digest,owner_id,job_id,session_id,device_id,key_digest,request_digest,result_ciphertext,created_at,expires_at) VALUES(decode('01','hex'),o,j,gen_random_uuid(),gen_random_uuid(),decode('02','hex'),decode('03','hex'),decode('04','hex'),n,n+interval '5 minutes');
 BEGIN
 UPDATE export_token SET consumed_at=expires_at WHERE digest=decode('01','hex');
 RAISE EXCEPTION 'expired consumption accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 DELETE FROM export_job WHERE owner_id=o AND id=j;
 IF EXISTS(SELECT 1 FROM export_token WHERE owner_id=o AND job_id=j) THEN RAISE EXCEPTION 'export token cascade failed'; END IF;
END $export$;
ROLLBACK;

BEGIN;
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000001',decode(md5('a@example.invalid'),'hex'),decode('00','hex'),'active');
DO $cleanup$
DECLARE o uuid := '00000000-0000-0000-0000-000000000001'; j uuid := gen_random_uuid();
BEGIN
 INSERT INTO artifact_cleanup(id,owner_id,object_key) VALUES(j,o,'fixture/unique');
 BEGIN
 UPDATE artifact_cleanup SET lease_id=gen_random_uuid() WHERE id=j;
 RAISE EXCEPTION 'partial cleanup lease accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
 INSERT INTO artifact_cleanup(id,owner_id,object_key) VALUES(gen_random_uuid(),o,'fixture/unique');
 RAISE EXCEPTION 'duplicate cleanup object accepted';
 EXCEPTION WHEN unique_violation THEN NULL; END;
 UPDATE artifact_cleanup SET lease_id=gen_random_uuid(),worker_id=gen_random_uuid(),lease_until=now()+interval '1 minute' WHERE id=j;
 BEGIN
 UPDATE artifact_cleanup SET verified_deleted_at=now() WHERE id=j;
 RAISE EXCEPTION 'completed cleanup retains lease';
 EXCEPTION WHEN check_violation THEN NULL; END;
 DELETE FROM account WHERE id=o;
 IF NOT EXISTS(SELECT 1 FROM artifact_cleanup WHERE id=j) THEN RAISE EXCEPTION 'cleanup lost on account deletion'; END IF;
 UPDATE artifact_cleanup SET verified_deleted_at=now(),lease_id=NULL,worker_id=NULL,lease_until=NULL WHERE id=j;
END $cleanup$;
ROLLBACK;

-- C24: plan columns set together; transitions carry codes only.
BEGIN;
INSERT INTO account(id,email_digest,email_ciphertext,status) VALUES ('00000000-0000-0000-0000-000000000003',decode(md5('c@example.invalid'),'hex'),decode('00','hex'),'active');
INSERT INTO program_version VALUES ('p','1','ru','hash','approved',now()+interval '1 day');
INSERT INTO enrollment(owner_id,id,program_id,version,locale,state,timezone,revision,stage,task_cap,available_start,available_end,quiet_start,quiet_end,start_local_date)
 VALUES ('00000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000003','p','1','ru','active','UTC',1,'practice',2,480,1260,1320,420,current_date);
DO $plan$
DECLARE o uuid := '00000000-0000-0000-0000-000000000003'; e uuid := '10000000-0000-0000-0000-000000000003';
BEGIN
 BEGIN
 UPDATE enrollment SET task_cap=NULL WHERE owner_id=o AND id=e;
 RAISE EXCEPTION 'partial plan accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
 UPDATE enrollment SET task_cap=4 WHERE owner_id=o AND id=e;
 RAISE EXCEPTION 'task cap above 3 accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
 UPDATE enrollment SET available_end=available_start WHERE owner_id=o AND id=e;
 RAISE EXCEPTION 'empty availability window accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO enrollment_transition(owner_id,id,enrollment_id,kind,from_value,to_value,occurred_at) VALUES (o,gen_random_uuid(),e,'state','baseline','active',now());
 BEGIN
 INSERT INTO enrollment_transition(owner_id,id,enrollment_id,kind,from_value,to_value,occurred_at) VALUES (o,gen_random_uuid(),e,'cause',NULL,'Felt bad today',now());
 RAISE EXCEPTION 'free text transition accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO sync_change(owner_id,entity_type,entity_id,revision) VALUES(o,'enrollmentTransition',gen_random_uuid(),1);
END $plan$;
ROLLBACK;
