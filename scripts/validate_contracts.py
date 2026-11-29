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
except Exception as exc:
    errors.append(f"SQLite: {exc}")
for error in errors:
    print(error, file=sys.stderr)
sys.exit(bool(errors))
