# 33. Threat model and security acceptance
Draft. Assets: local journal, observations, account tokens, consent, content signing keys, admin privileges, restriction state. Trust boundaries: device/OS, API, database, admin origin, email provider, store, optional AI. Assume malicious client, stolen token, compromised device, abusive admin and network failure.
| Threat | Control | Verification |
|---|---|---|
| Cross-account access | owner-scoped queries, composite FK, deny by default | SEC01 foreign IDs |
| OTP abuse | atomic consume, rate limits, generic responses | SEC02 enumeration and concurrency |
| Token replay | rotation, family revocation | SEC03 replay |
| Local theft | encrypted DB, OS key storage, no plaintext backup | SEC04 extraction test |
| Consent race | server checks at commit, purpose-scoped queue | SEC05 revoke during sync |
| Deleted data resurrection | tombstones, snapshot filtering | SEC06 stale device |
| Content tampering | signed manifest, pinned hash, expiry | SEC07 invalid signature |
| Malicious admin | MFA, independent approval, audit | SEC08 self-approval |
| Unsafe restriction | local consent, bounded expiry, fail-open | SEC09 offline override |
| AI prompt injection | untrusted inputs, allowlisted intents, no tools/state mutation | SEC10 adversarial corpus |
| Sensitive logging | structured allowlist, redaction, no raw journal | SEC11 log scan |
| Supply chain | lockfiles, dependency scan, signed releases | SEC12 CI gate |
| Resource exhaustion | size limits, quotas, bounded retries | SEC13 load test |
| Export theft | recent authentication, short-lived single-use link | SEC14 replay |
| Backup leakage | encrypted backups, scoped access, purge policy | SEC15 restore drill |
## Incident procedure
Classify severity; contain affected service or revoke content/credentials; preserve sanitized evidence; assess affected users and legal reporting with counsel; communicate accurately; restore only after verification; record postmortem. Safety and local mode remain available where possible. No promises of continuous monitoring.
## Release criteria
No unresolved critical/high security findings; independent review of authentication, crypto, admin access and restriction adapter. Threat review on architecture change. Specific rate limits, retention, key rotation and notification deadlines require owner/legal/security approval. Tests are specified, not executed.
