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

## Deletion and consent concurrency acceptance contract
Serialize deletion initiation, consent changes and owner mutations on the account row before feed-state and entity locks. Recheck active account, device and purpose consent inside the mutation transaction, including cached idempotency replies. Deletion initiation atomically marks account deleting, records deletion ledger/job, revokes sessions and invalidates export authorization. A deleting account cannot refresh, import, sync, create snapshots or redeem exports. Already transmitted bytes cannot be recalled; terminate active streams when revocation is detected. Workers recheck authorization before publishing artifacts; purge orphan artifacts on retry. Regrant of consent creates a new revision and does not revive old queues, snapshot tokens or export tokens. Restore ledger must be held outside the restored backup generation, verified before traffic and replayed idempotently; missing ledger blocks restoration. Purge dependency order must include snapshot staging, import provenance, sync_owner_state and all owner-scoped records before account removal; preserve only approved minimal deletion ledger and job metadata. Local independent guest data is not deleted by cloud account deletion. RET-09 mutation races deletion; RET-10 regrant cannot revive stale token; RET-11 export completion races deletion; RET-12 missing restore ledger blocks traffic; RET-13 repeated deletion request is idempotent; RET-14 old device cannot recreate deleted account identity. These are acceptance specifications, not executed tests. Exact worker grants and purge implementation remain release blockers.
