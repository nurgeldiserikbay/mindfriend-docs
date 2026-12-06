-- Separate admin database/schema and credentials; reference DDL, PostgreSQL 15+.
CREATE TABLE admin_identity(id uuid PRIMARY KEY, email text NOT NULL UNIQUE, disabled_at timestamptz);
CREATE TABLE admin_factor(id uuid PRIMARY KEY, admin_id uuid NOT NULL REFERENCES admin_identity, credential_id bytea NOT NULL UNIQUE, public_key bytea NOT NULL, sign_count bigint NOT NULL DEFAULT 0 CHECK(sign_count>=0), revoked_at timestamptz);
CREATE TABLE admin_challenge(id uuid PRIMARY KEY, admin_id uuid NOT NULL REFERENCES admin_identity, challenge_digest bytea NOT NULL UNIQUE, purpose text NOT NULL CHECK(purpose IN ('login','step_up','register')), expires_at timestamptz NOT NULL, consumed_at timestamptz);
CREATE TABLE admin_session(id uuid PRIMARY KEY, admin_id uuid NOT NULL REFERENCES admin_identity, token_digest bytea NOT NULL UNIQUE, mfa_at timestamptz NOT NULL, idle_expires_at timestamptz NOT NULL, absolute_expires_at timestamptz NOT NULL, revoked_at timestamptz, CHECK(mfa_at<idle_expires_at AND idle_expires_at<=absolute_expires_at));
CREATE TABLE admin_role(admin_id uuid REFERENCES admin_identity, role text CHECK(role IN ('editor','reviewer','publisher','security_admin','auditor','support')), PRIMARY KEY(admin_id,role));
CREATE TABLE role_proposal(id uuid PRIMARY KEY, target_id uuid NOT NULL REFERENCES admin_identity, proposer_id uuid NOT NULL REFERENCES admin_identity, approver_id uuid REFERENCES admin_identity, role text NOT NULL CHECK(role IN ('editor','reviewer','publisher','security_admin','auditor','support')), action text NOT NULL CHECK(action IN ('grant','revoke')), status text NOT NULL CHECK(status IN ('pending','approved','rejected','expired')), expires_at timestamptz NOT NULL, CHECK(target_id<>proposer_id), CHECK(approver_id IS NULL OR (approver_id<>proposer_id AND approver_id<>target_id)), CHECK(status<>'approved' OR approver_id IS NOT NULL));
CREATE TABLE content_revision(id uuid PRIMARY KEY, program_id text NOT NULL, locale text NOT NULL CHECK(locale IN ('ru','kk','en')), revision bigint NOT NULL CHECK(revision>0), content_hash text NOT NULL, author_id uuid NOT NULL REFERENCES admin_identity, status text NOT NULL CHECK(status IN ('draft','submitted','in_review','approved','rejected','published','retired','revoked')), UNIQUE(program_id,locale,revision), UNIQUE(id,content_hash));
CREATE TABLE revision_review(id uuid PRIMARY KEY, revision_id uuid NOT NULL, content_hash text NOT NULL, reviewer_id uuid NOT NULL REFERENCES admin_identity, kind text NOT NULL CHECK(kind IN ('clinical','license','locale')), decision text NOT NULL CHECK(decision IN ('approve','reject')), expires_at timestamptz NOT NULL, FOREIGN KEY(revision_id,content_hash) REFERENCES content_revision(id,content_hash));
CREATE TABLE publication(id uuid PRIMARY KEY, revision_id uuid NOT NULL UNIQUE REFERENCES content_revision, publisher_id uuid NOT NULL REFERENCES admin_identity, manifest_hash text NOT NULL, published_at timestamptz NOT NULL, revoked_at timestamptz);
CREATE TABLE admin_audit(id uuid PRIMARY KEY, actor_id uuid REFERENCES admin_identity, action text NOT NULL, target_id uuid, outcome text NOT NULL, recorded_at timestamptz NOT NULL);
-- Transaction checks: current roles, independent author/reviewer/publisher,
-- valid reviews for exact hash, serialized publish/revoke, last security admin protection.
-- Runtime must not have access to user journal, observations or restriction state.
-- Audit insert-only grants and separate migration role required; not provisioned.

ALTER TABLE admin_factor ADD COLUMN created_at timestamptz NOT NULL DEFAULT now();
CREATE TABLE factor_enrollment_proposal(id uuid PRIMARY KEY, target_id uuid NOT NULL REFERENCES admin_identity, proposer_id uuid NOT NULL REFERENCES admin_identity, approver_id uuid REFERENCES admin_identity, purpose text NOT NULL CHECK(purpose IN ('invitation','recovery')), status text NOT NULL CHECK(status IN ('pending','approved','rejected','expired')), expires_at timestamptz NOT NULL, CHECK(target_id<>proposer_id), CHECK(approver_id IS NULL OR (approver_id<>target_id AND approver_id<>proposer_id)), CHECK(status<>'approved' OR approver_id IS NOT NULL));
CREATE TABLE factor_enrollment_credential(id uuid PRIMARY KEY, proposal_id uuid NOT NULL UNIQUE REFERENCES factor_enrollment_proposal, digest bytea NOT NULL UNIQUE, expires_at timestamptz NOT NULL, consumed_at timestamptz);
ALTER TABLE admin_challenge ADD COLUMN enrollment_credential_id uuid REFERENCES factor_enrollment_credential;
-- Transaction must verify proposal approval, target binding, current role and single consumption; no raw credential stored.

-- ---------------------------------------------------------------------------
-- Implementation alignment (36 C47–C51, C53, C58, C59): what the admin
-- service added (mindfriend-admin api/migrations 0001–0003).
-- C47: no e-mail enumeration (challenge before identity is known), step-up bound to a session.
ALTER TABLE admin_challenge ALTER COLUMN admin_id DROP NOT NULL,
 ADD COLUMN session_id uuid REFERENCES admin_session,
 ADD COLUMN created_at timestamptz NOT NULL DEFAULT now(),
 ADD CONSTRAINT admin_challenge_step_up_session CHECK(purpose <> 'step_up' OR session_id IS NOT NULL),
 ADD CONSTRAINT admin_challenge_register_admin CHECK(purpose <> 'register' OR admin_id IS NOT NULL);
-- C48: CSRF digest per session; suspension and creator on the identity.
ALTER TABLE admin_session ADD COLUMN csrf_digest bytea NOT NULL,
 ADD COLUMN created_at timestamptz NOT NULL DEFAULT now();
ALTER TABLE admin_identity ADD COLUMN created_at timestamptz NOT NULL DEFAULT now(),
 ADD COLUMN created_by uuid REFERENCES admin_identity,
 ADD COLUMN suspended_at timestamptz;
-- C49: proposer-less bootstrap purpose (AF-14) and its one-way switch.
ALTER TABLE factor_enrollment_proposal ALTER COLUMN proposer_id DROP NOT NULL,
 DROP CONSTRAINT factor_enrollment_proposal_purpose_check,
 ADD CONSTRAINT factor_enrollment_proposal_purpose_check CHECK(purpose IN ('invitation','recovery','bootstrap')),
 ADD CONSTRAINT factor_enrollment_bootstrap_proposer CHECK((purpose = 'bootstrap') = (proposer_id IS NULL));
CREATE TABLE bootstrap_state(singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton), disabled_at timestamptz);
-- C50: WebAuthn credential id as base64url text, plus transports.
ALTER TABLE admin_factor ALTER COLUMN credential_id TYPE text USING encode(credential_id,'base64'),
 ADD CONSTRAINT admin_factor_credential_length CHECK(length(credential_id) BETWEEN 16 AND 1400),
 ADD COLUMN transports text[] NOT NULL DEFAULT '{}';
-- C51: reason code for denied or failed attempts; codes only, never payloads.
ALTER TABLE admin_audit ADD COLUMN reason text CHECK(reason ~ '^[a-z_]{1,64}$'),
 ADD CONSTRAINT admin_audit_outcome CHECK(outcome IN ('success','denied','failed'));
-- C53: reviewer qualification per review type and locale.
CREATE TABLE reviewer_qualification(
 admin_id uuid NOT NULL REFERENCES admin_identity,
 kind text NOT NULL CHECK(kind IN ('clinical','license','locale')),
 locale text NOT NULL DEFAULT '*' CHECK(locale IN ('*','ru','kk','en')),
 granted_by uuid NOT NULL REFERENCES admin_identity, granted_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(admin_id,kind,locale), CHECK((kind = 'locale') = (locale <> '*')), CHECK(granted_by <> admin_id)
);
-- C58: a review records the revision and hash it approved; in-place revision
-- bumps invalidate it by mismatch instead of a foreign key.
ALTER TABLE revision_review DROP CONSTRAINT revision_review_revision_id_content_hash_fkey,
 ADD COLUMN revision bigint NOT NULL CHECK(revision>0);
-- C59: signed catalog releases; exact bytes, key id, strictly increasing sequence.
CREATE TABLE catalog_release(
 sequence bigint PRIMARY KEY CHECK(sequence>0), body text NOT NULL,
 signature text NOT NULL CHECK(signature ~ '^[A-Za-z0-9_-]{86}$'),
 key_id text NOT NULL CHECK(key_id ~ '^[a-z0-9-]{1,64}$'),
 issued_at timestamptz NOT NULL, expires_at timestamptz NOT NULL, CHECK(expires_at>issued_at)
);
-- INF07/ADR-30: detached signing. Unsigned release bodies wait here for the
-- offline signature; the accepted signature copies the row into
-- catalog_release under the same sequence. Insert-only.
CREATE TABLE catalog_release_pending(
 sequence bigint PRIMARY KEY CHECK(sequence>0), body text NOT NULL,
 key_id text NOT NULL CHECK(key_id ~ '^[a-z0-9-]{1,64}$'),
 issued_at timestamptz NOT NULL, expires_at timestamptz NOT NULL, CHECK(expires_at>issued_at)
);
-- A10 (C56): immutable revisions of the whole safety resource directory
-- (doc 55 rows as JSON) and reviews bound to the exact hash.
CREATE TABLE safety_directory(
 revision integer PRIMARY KEY CHECK(revision>0),
 entries jsonb NOT NULL CHECK(jsonb_typeof(entries)='array' AND jsonb_array_length(entries)<=500),
 content_hash text NOT NULL CHECK(content_hash ~ '^[0-9a-f]{64}$'),
 author_id uuid NOT NULL REFERENCES admin_identity,
 status text NOT NULL CHECK(status IN ('draft','submitted','in_review','approved','rejected','published','superseded')),
 created_at timestamptz NOT NULL DEFAULT now(), published_at timestamptz,
 publisher_id uuid REFERENCES admin_identity,
 CHECK((status='published') <= (published_at IS NOT NULL))
);
CREATE UNIQUE INDEX safety_directory_one_live ON safety_directory((true)) WHERE status='published';
CREATE TABLE safety_directory_review(
 id uuid PRIMARY KEY, revision integer NOT NULL REFERENCES safety_directory,
 content_hash text NOT NULL, reviewer_id uuid NOT NULL REFERENCES admin_identity,
 kind text NOT NULL CHECK(kind IN ('clinical','locale')),
 locale text NOT NULL CHECK(locale IN ('*','ru','kk','en')),
 decision text NOT NULL CHECK(decision IN ('approve','reject')),
 expires_at timestamptz NOT NULL, CHECK((kind='locale') = (locale<>'*')),
 UNIQUE(revision,content_hash,reviewer_id,kind,locale)
);
