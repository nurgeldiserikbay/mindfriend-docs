-- Reference SQLite schema; encryption supplied by selected platform library.
PRAGMA foreign_keys=ON;
BEGIN;
CREATE TABLE workspace(id TEXT PRIMARY KEY, kind TEXT NOT NULL CHECK(kind IN ('guest','account')), account_id TEXT, schema_version INTEGER NOT NULL CHECK(schema_version>0), CHECK((kind='guest' AND account_id IS NULL) OR (kind='account' AND account_id IS NOT NULL)));
CREATE TABLE content_package(program_id TEXT, version TEXT, locale TEXT CHECK(locale IN ('ru','kk','en')), hash TEXT NOT NULL, signature TEXT NOT NULL, expires_at INTEGER NOT NULL, revoked INTEGER NOT NULL DEFAULT 0 CHECK(revoked IN (0,1)), PRIMARY KEY(program_id,version,locale));
CREATE TABLE enrollment(id TEXT PRIMARY KEY, program_id TEXT NOT NULL, version TEXT NOT NULL, locale TEXT NOT NULL, state TEXT NOT NULL CHECK(state IN ('draft','baseline','active','maintenance','paused','completed','stopped')), safety_hold INTEGER NOT NULL CHECK(safety_hold IN (0,1)), timezone TEXT NOT NULL, revision INTEGER NOT NULL CHECK(revision>0), FOREIGN KEY(program_id,version,locale) REFERENCES content_package);
CREATE UNIQUE INDEX one_active ON enrollment((1)) WHERE state IN ('baseline','active','maintenance','paused');
CREATE TABLE goal(id TEXT PRIMARY KEY, metric TEXT NOT NULL, target REAL, revision INTEGER NOT NULL CHECK(revision>0));
CREATE TABLE task_occurrence(id TEXT PRIMARY KEY, enrollment_id TEXT NOT NULL REFERENCES enrollment(id), card_id TEXT NOT NULL, sequence INTEGER NOT NULL CHECK(sequence>0), local_date TEXT NOT NULL, intended_time TEXT, timezone TEXT NOT NULL, offset_minutes INTEGER, window_start INTEGER, window_end INTEGER, revision INTEGER NOT NULL CHECK(revision>0), UNIQUE(enrollment_id,card_id,sequence), CHECK((window_start IS NULL AND window_end IS NULL) OR (window_start IS NOT NULL AND window_end IS NOT NULL AND window_end>window_start)));
CREATE TABLE task_event(operation_id TEXT PRIMARY KEY, occurrence_id TEXT NOT NULL REFERENCES task_occurrence(id), type TEXT NOT NULL CHECK(type IN ('in_progress','done','skipped','cancelled','rescheduled','corrected')), occurred_at INTEGER NOT NULL, payload TEXT NOT NULL);
CREATE TABLE observation(id TEXT PRIMARY KEY, source TEXT NOT NULL CHECK(source IN ('manual','os')), metric TEXT NOT NULL, scope_hash TEXT NOT NULL, local_date TEXT NOT NULL, coverage TEXT NOT NULL CHECK(coverage IN ('full','partial','missing')), value REAL, revision INTEGER NOT NULL CHECK(revision>0), CHECK((coverage='missing' AND value IS NULL) OR (coverage<>'missing' AND value IS NOT NULL)));
CREATE TABLE check_in(id TEXT PRIMARY KEY, measure TEXT NOT NULL, value REAL NOT NULL, local_date TEXT NOT NULL, revision INTEGER NOT NULL CHECK(revision>0));
CREATE TABLE journal_entry(id TEXT PRIMARY KEY, ciphertext BLOB NOT NULL, key_version INTEGER NOT NULL CHECK(key_version>0), revision INTEGER NOT NULL CHECK(revision>0));
CREATE TABLE proposal(id TEXT PRIMARY KEY, enrollment_id TEXT NOT NULL REFERENCES enrollment(id), base_revision INTEGER NOT NULL CHECK(base_revision>0), patch TEXT NOT NULL, expires_at INTEGER NOT NULL, status TEXT NOT NULL CHECK(status IN ('pending','accepted','rejected','expired')));
CREATE TABLE consent(purpose TEXT, revision INTEGER CHECK(revision>0), granted INTEGER NOT NULL CHECK(granted IN (0,1)), policy_version TEXT NOT NULL, recorded_at INTEGER NOT NULL, PRIMARY KEY(purpose,revision));
CREATE TABLE restriction_rule(id TEXT PRIMARY KEY, device_id TEXT NOT NULL, scope TEXT NOT NULL, consent_revision INTEGER NOT NULL, expires_at INTEGER NOT NULL, mode TEXT NOT NULL CHECK(mode IN ('reminder','enforced')), revision INTEGER NOT NULL CHECK(revision>0), state TEXT NOT NULL);
CREATE TABLE safety_control(id INTEGER PRIMARY KEY CHECK(id=1), disable_epoch INTEGER NOT NULL CHECK(disable_epoch>=0), hold INTEGER NOT NULL CHECK(hold IN (0,1)), updated_at INTEGER NOT NULL);
CREATE TABLE notification_job(id TEXT PRIMARY KEY, occurrence_id TEXT NOT NULL REFERENCES task_occurrence(id), revision INTEGER NOT NULL, scheduled_at INTEGER NOT NULL, status TEXT NOT NULL CHECK(status IN ('pending','scheduled','cancelled','failed')));
CREATE TABLE outbox(operation_id TEXT PRIMARY KEY, entity TEXT NOT NULL CHECK(entity IN ('goal','enrollment','task_event','observation','check_in','journal_entry')), base_revision INTEGER NOT NULL CHECK(base_revision>=0), payload TEXT NOT NULL, purpose TEXT NOT NULL, status TEXT NOT NULL CHECK(status IN ('pending','sending','conflict')));
CREATE TABLE sync_state(id INTEGER PRIMARY KEY CHECK(id=1), cursor TEXT, account_id TEXT NOT NULL, last_success INTEGER);
CREATE TABLE tombstone(entity TEXT, id TEXT, revision INTEGER NOT NULL CHECK(revision>0), deleted_at INTEGER NOT NULL, PRIMARY KEY(entity,id));
CREATE TABLE migration_history(version INTEGER PRIMARY KEY, checksum TEXT NOT NULL, applied_at INTEGER NOT NULL);
CREATE INDEX task_date ON task_occurrence(local_date);
CREATE INDEX event_occurrence ON task_event(occurrence_id,occurred_at);
CREATE INDEX observation_date ON observation(metric,source,local_date);
COMMIT;
-- Application transactions must enforce guest/no outbox, consent, event transitions,
-- timezone validation, one workspace per file, and emergency release independent of DB.
-- No encryption or migration execution is implied by this reference.
