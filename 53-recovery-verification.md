# 53. Recovery verification and deletion replay
Normative supplement to 34 and 50; does not change their proposed retention or RPO/RTO. No production deployment or test execution.
## Restore gate
Restore to isolated network with outbound email, AI, notifications and exports disabled. Record backup identifier, recovery timestamp and integrity digest. Verify schema and migration compatibility. Obtain independent deletion ledger watermark; replay all entries after backup watermark through a fixed cutoff. Freeze or durably capture concurrent deletion and revocation requests; reconcile through final cutoff before traffic switch. If ledger missing, signature/integrity invalid or replay incomplete, remain isolated. Never restore local restriction rules.
## Replay invariants
Deletion wins over restored account, session, export, job and user content. Revoked purpose consent prevents new processing and cancels queued work. Replaying an entry twice is harmless. Ledger identifiers must be minimal, access restricted and retention aligned with 50. Revoke restored refresh sessions before reopening authentication. Old clients must reconcile snapshot and tombstones before upload; stale changes cannot resurrect data. Content revocations and signing key status must be reconciled against current trusted records.
## Verification matrix
| ID | Fixture | Expected |
|---|---|---|
| DR01 | Backup predates deletion | Deleted account cannot authenticate or read |
| DR02 | Backup predates consent revoke | Purpose-specific jobs and upload denied |
| DR03 | Duplicate ledger entry | Same final state |
| DR04 | Ledger missing or gap | Traffic switch blocked |
| DR05 | Deletion during restore | Final cutoff includes request |
| DR06 | Old refresh token | Rejected |
| DR07 | Stale offline client | No resurrection |
| DR08 | Revoked content in backup | Not served as approved |
| DR09 | Restored pending export | No stale delivery |
| DR10 | Corrupt backup | Rejected |
| DR11 | Cloud unavailable | Local safety and override work |
| DR12 | Recovery timing | Actual RPO/RTO recorded against 34 |
## Evidence
Record artifact digest, backup and ledger cutoffs, test fixture IDs, sanitized results, actual RPO/RTO, exceptions and independent approver. No raw user content in evidence. Failed invariant blocks reopening. Run before pilot and quarterly as proposed in 34.
## Remaining implementation decisions
Independent ledger storage/provider, atomic cutoff protocol, worker persistence and executable replay procedures require implementation design and security/legal review. This document defines acceptance behavior only.
