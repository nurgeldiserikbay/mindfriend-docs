# 50. Retention and deletion contract
Proposed engineering defaults, pending owner/legal/security approval; not legal conclusions.
| Data | Proposed maximum |
|---|---|
| OTP challenge | expiry plus 24 hours |
| Guest import staging | 15 minutes; purge within 24 hours |
| Snapshot staging | 15 minutes; purge within 24 hours |
| Export artifact | 24 hours |
| Export token | 5 minutes; digest purge within 24 hours |
| Sync change feed and tombstones | 90 days; older cursor requires full snapshot |
| Idempotency receipts | 90 days; older retries require reconciliation, not blind replay |
| Redacted security audit | 90 days, subject to legal hold |
| Encrypted backup | 30 days |
User content retained until explicit deletion or approved account lifecycle policy; no silent inactivity deletion. Consent revocation stops new processing immediately and purges affected queues; deletion request revokes sessions, cancels exports, records minimal deletion ledger and purges live data within proposed 30 days. Backup restoration must replay ledger before serving traffic. Ledger retained at least until all affected backups expire; no raw journal or email in ledger. Legal hold is narrowly scoped, documented and access restricted. Never promise physical erasure before verified completion.
Snapshot uses fixed cursor and consent revision; expired cursor resets via full snapshot, preserving unsynced local changes. Tombstone expiry must not resurrect stale data: old clients cannot upload stale revisions after reset; explicit reconciliation required. Tests RET-01 expiry boundary, RET-02 revoked consent mid-export, RET-03 deletion vs export, RET-04 expired cursor, RET-05 stale resurrection, RET-06 restore ledger, RET-07 purge retry, RET-08 legal hold isolation. Job schema and executable purge functions pending.
