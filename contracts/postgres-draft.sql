-- Documentation reference only; not a production migration.
-- PostgreSQL 15+. Retention, RLS deployment and migration tests pending.
CREATE TABLE account (
 id uuid PRIMARY KEY, email text NOT NULL UNIQUE,
 status text NOT NULL CHECK(status IN ('pending','active','deleting')),
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE device (
 owner_id uuid REFERENCES account(id), id uuid NOT NULL,
 revoked_at timestamptz, PRIMARY KEY(owner_id,id)
);
CREATE TABLE consent (
 owner_id uuid REFERENCES account(id), purpose text NOT NULL,
 revision bigint CHECK(revision>0), granted boolean NOT NULL,
 policy_version text NOT NULL, recorded_at timestamptz NOT NULL,
 PRIMARY KEY(owner_id,purpose,revision)
);
CREATE TABLE program_version (
 program_id text, version text, locale text CHECK(locale IN ('ru','kk','en')),
 content_hash text NOT NULL, status text NOT NULL CHECK(status IN ('draft','approved','revoked','retired')),
 expires_at timestamptz NOT NULL, PRIMARY KEY(program_id,version,locale)
);
CREATE TABLE goal (
 owner_id uuid REFERENCES account(id), id uuid, metric text NOT NULL,
 target numeric, revision bigint NOT NULL CHECK(revision>0), deleted_at timestamptz,
 PRIMARY KEY(owner_id,id)
);
CREATE TABLE enrollment (
 owner_id uuid REFERENCES account(id), id uuid,
 program_id text NOT NULL, version text NOT NULL, locale text NOT NULL,
 state text NOT NULL CHECK(state IN ('draft','baseline','active','maintenance','paused','completed','stopped')),
 safety_hold boolean NOT NULL DEFAULT false, timezone text NOT NULL,
 revision bigint NOT NULL CHECK(revision>0),
 PRIMARY KEY(owner_id,id),
 FOREIGN KEY(program_id,version,locale) REFERENCES program_version
);
CREATE UNIQUE INDEX one_primary_enrollment ON enrollment(owner_id)
 WHERE state IN ('baseline','active','maintenance');
CREATE TABLE task_occurrence (
 owner_id uuid, id uuid, enrollment_id uuid NOT NULL, card_id text NOT NULL,
 sequence integer NOT NULL CHECK(sequence>0), local_date date NOT NULL,
 window_start timestamptz, window_end timestamptz, revision bigint NOT NULL CHECK(revision>0),
 PRIMARY KEY(owner_id,id), FOREIGN KEY(owner_id,enrollment_id) REFERENCES enrollment,
 UNIQUE(owner_id,enrollment_id,card_id,sequence),
 CHECK((window_start IS NULL AND window_end IS NULL) OR
 (window_start IS NOT NULL AND window_end IS NOT NULL AND window_end>window_start))
);
CREATE TABLE task_event (
 owner_id uuid, id uuid, occurrence_id uuid NOT NULL, operation_id uuid NOT NULL,
 event_type text NOT NULL CHECK(event_type IN ('in_progress','done','skipped','cancelled','rescheduled','corrected')),
 occurred_at timestamptz NOT NULL, payload jsonb NOT NULL DEFAULT '{}',
 PRIMARY KEY(owner_id,id), UNIQUE(owner_id,operation_id),
 FOREIGN KEY(owner_id,occurrence_id) REFERENCES task_occurrence
);
CREATE TABLE observation (
 owner_id uuid REFERENCES account(id), id uuid, metric text NOT NULL,
 source text NOT NULL CHECK(source IN ('manual','os')), local_date date NOT NULL,
 coverage text NOT NULL CHECK(coverage IN ('full','partial','missing')),
 value numeric, scope_hash text NOT NULL,
 PRIMARY KEY(owner_id,id), CHECK((coverage='missing' AND value IS NULL) OR (coverage<>'missing' AND value IS NOT NULL))
);
CREATE TABLE check_in (
 owner_id uuid REFERENCES account(id), id uuid, measure text NOT NULL,
 value numeric NOT NULL, local_date date NOT NULL, revision bigint NOT NULL CHECK(revision>0),
 PRIMARY KEY(owner_id,id)
);
CREATE TABLE journal_entry (
 owner_id uuid REFERENCES account(id), id uuid, ciphertext bytea NOT NULL,
 key_version integer NOT NULL CHECK(key_version>0), revision bigint NOT NULL CHECK(revision>0),
 deleted_at timestamptz, PRIMARY KEY(owner_id,id)
);
CREATE TABLE adaptation_proposal (
 owner_id uuid, id uuid, enrollment_id uuid NOT NULL, base_revision bigint NOT NULL CHECK(base_revision>0),
 patch jsonb NOT NULL, status text NOT NULL CHECK(status IN ('pending','accepted','rejected','expired')),
 expires_at timestamptz NOT NULL, PRIMARY KEY(owner_id,id),
 FOREIGN KEY(owner_id,enrollment_id) REFERENCES enrollment
);
CREATE TABLE sync_change (
 owner_id uuid REFERENCES account(id), cursor bigint GENERATED ALWAYS AS IDENTITY,
 entity_type text NOT NULL, entity_id uuid NOT NULL, revision bigint NOT NULL CHECK(revision>0),
 tombstone boolean NOT NULL DEFAULT false, PRIMARY KEY(owner_id,cursor)
);
CREATE TABLE idempotency (
 owner_id uuid REFERENCES account(id), operation_id uuid, payload_hash text NOT NULL,
 result_ref text NOT NULL, created_at timestamptz NOT NULL DEFAULT now(), PRIMARY KEY(owner_id,operation_id)
);
CREATE TABLE content_approval (
 id uuid PRIMARY KEY, content_hash text NOT NULL, reviewer_id uuid NOT NULL,
 locale text NOT NULL CHECK(locale IN ('ru','kk','en')), decision text NOT NULL CHECK(decision IN ('approved','rejected')),
 expires_at timestamptz NOT NULL
);
CREATE TABLE audit_event (
 id uuid PRIMARY KEY, actor_id uuid NOT NULL, action text NOT NULL, target_id uuid,
 recorded_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE auth_session (
 owner_id uuid, id uuid, device_id uuid NOT NULL, refresh_digest bytea NOT NULL UNIQUE,
 expires_at timestamptz NOT NULL, revoked_at timestamptz,
 PRIMARY KEY(owner_id,id), FOREIGN KEY(owner_id,device_id) REFERENCES device
);
-- Restriction rules deliberately absent: local only.
-- Pending: OTP challenge storage, session rotation history, pending enrollment,
-- card-version FK, RLS roles/policies, tombstone retention, local SQLite counterpart,
-- transaction-level transition checks and executable migration validation.
