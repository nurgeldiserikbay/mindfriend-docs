"""Validate documentation contracts; run from repository root."""
import json
import pathlib
import sqlite3
import sys
from openapi_spec_validator import validate

root = pathlib.Path(__file__).resolve().parents[1]
errors = []
for name in ("openapi.json", "admin-openapi.json"):
    try:
        doc = json.loads((root / "contracts" / name).read_text())
        validate(doc)
        ids = [op["operationId"] for path in doc["paths"].values()
               for method, op in path.items()
               if method in {"get","post","put","patch","delete"}]
        assert len(ids) == len(set(ids)), "duplicate operationId"
        print(name, "PASS", len(ids), "operations")
    except Exception as exc:
        errors.append(f"{name}: {exc}")
try:
    db = sqlite3.connect(":memory:")
    db.execute("PRAGMA foreign_keys=ON")
    db.executescript((root / "contracts/sqlite-draft.sql").read_text())
    for (table,) in db.execute("SELECT name FROM sqlite_master WHERE type='table'"):
        quoted = '"' + table.replace('"', '""') + '"'
        db.execute("EXPLAIN INSERT INTO " + quoted + " DEFAULT VALUES").fetchall()
    assert not db.execute("PRAGMA foreign_key_check").fetchall()
    print("SQLite DDL PASS")
    fixtures = [
        ("screen_minutes", "os", "full", 0, True),
        ("screen_minutes", "os", "missing", None, True),
        ("screen_minutes", "os", "missing", 0, False),
        ("screen_minutes", "manual", "full", -1, False),
        ("tasks_started", "manual", "full", 1.5, False),
        ("tasks_started", "os", "full", 1, False),
        ("tasks_started", "manual", "full", 1001, False),
        ("tasks_started", "manual", "full", 3, True),
        ("screen_minutes", "manual", "full", "invalid", False),
    ]
    for i, (metric, source, coverage, value, expected) in enumerate(fixtures):
        try:
            db.execute("INSERT INTO observation(timezone,id,source,metric,scope_hash,local_date,coverage,value,revision) VALUES(?,?,?,?,?,?,?,?,?)",
                       ("Asia/Almaty", str(i), source, metric, "scope", "2026-11-29", coverage, value, 1))
            actual = True
        except sqlite3.IntegrityError:
            actual = False
        assert actual == expected, f"observation fixture {i}: {actual} != {expected}"
    print("SQLite observation fixtures PASS", len(fixtures))
    goals = [
        ("screen_minutes", 0, True),
        ("screen_minutes", 1440, True),
        ("screen_minutes", 1441, False),
        ("screen_minutes", -1, False),
        ("screen_minutes", "invalid", False),
        ("tasks_started", 1000, True),
        ("tasks_started", 1001, False),
        ("focus_intervals", 1.5, False),
        ("routine_events", None, True),
        ("unknown", None, False),
    ]
    for i, (metric, target, expected) in enumerate(goals):
        try:
            db.execute("INSERT INTO goal(id,metric,target,revision) VALUES(?,?,?,1)",
                       (str(i), metric, target))
            actual = True
        except sqlite3.IntegrityError:
            actual = False
        assert actual == expected, f"goal fixture {i}: {actual} != {expected}"
    print("SQLite goal fixtures PASS", len(goals))
    db.execute("INSERT INTO snapshot_stage(snapshot_id,account_id,device_id,consent_revision,snapshot_cursor,next_page_token,expires_at) VALUES('s','a','d',1,'c','next',100)")
    db.execute("INSERT INTO snapshot_stage_item VALUES('s','goal','g',1,0,'{}')")
    for sql in [
        "UPDATE snapshot_stage SET complete=1 WHERE snapshot_id='s'",
        "INSERT INTO snapshot_stage_item VALUES('s','goal','bad',1,1,'{}')",
        "INSERT INTO snapshot_stage_item VALUES('missing','goal','g',1,0,'{}')",
    ]:
        try:
            db.execute(sql)
        except sqlite3.IntegrityError:
            continue
        raise AssertionError("snapshot constraint accepted invalid state: " + sql)
    db.execute("UPDATE snapshot_stage SET complete=1,next_page_token=NULL WHERE snapshot_id='s'")
    db.execute("DELETE FROM snapshot_stage WHERE snapshot_id='s'")
    assert db.execute("SELECT count(*) FROM snapshot_stage_item").fetchone()[0] == 0
    print("SQLite snapshot fixtures PASS", 5)
    review_fixtures = [
        ("INSERT INTO check_in(timezone,id,measure,value,local_date,revision) VALUES('Asia/Almaty','c1','perceived_burden',3,'2026-12-01',1)", True),
        ("INSERT INTO check_in(timezone,id,measure,value,local_date,revision) VALUES('Asia/Almaty','c2','wellbeing_change',0,'2026-12-01',1)", True),
        ("INSERT INTO check_in(timezone,id,measure,value,local_date,revision) VALUES('Asia/Almaty','c3','wellbeing_change',5,'2026-12-01',1)", False),
        ("INSERT INTO journal_entry(id,ciphertext,key_version,revision,kind) VALUES('j1',x'00',1,1,'task_artifact')", False),
        ("INSERT INTO journal_entry(id,ciphertext,key_version,revision,kind,occurrence_id) VALUES('j2',x'00',1,1,'journal','missing')", False),
        ("INSERT INTO journal_entry(id,ciphertext,key_version,revision) VALUES('j3',x'00',1,1)", True),
        ("INSERT INTO safety_resource VALUES('2026.12.0','KZ','emergency-112','emergency','ru','112',NULL,'24/7','https://example.invalid','2026-12-01',0,'pending')", False),
        ("INSERT INTO safety_resource VALUES('2026.12.0','KZ','emergency-112','emergency','ru','112','112','24/7','https://example.invalid','2026-12-01',0,'pending')", True),
    ]
    for sql, expected in review_fixtures:
        try:
            db.execute(sql)
            actual = True
        except sqlite3.IntegrityError:
            actual = False
        assert actual == expected, f"review fixture: {sql}: {actual} != {expected}"
    print("SQLite review/safety fixtures PASS", len(review_fixtures))
except Exception as exc:
    errors.append(f"SQLite: {exc}")
for error in errors:
    print(error, file=sys.stderr)
sys.exit(bool(errors))
