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
except Exception as exc:
    errors.append(f"SQLite: {exc}")
for error in errors:
    print(error, file=sys.stderr)
sys.exit(bool(errors))
