# 27. Authentication and session contract
Status: proposed normative specification; owner and security review pending. Local mode never requires account, network, subscription or AI.
## Identity
Guest workspace has random local UUID and device-protected encryption key, not a server identity. Cloud account uses verified email via one-time code; no password in MVP. Email normalization: trim and lowercase domain, preserve local part; no provider-specific alias collapsing. Account identifier immutable UUID. Never merge identities solely by matching display name.
## Endpoint contracts (to be incorporated into OpenAPI)
| Method/path | Request | Success |
|---|---|---|
| POST /v1/auth/challenges | email, locale | 202 challengeId, expiresIn |
| POST /v1/auth/verify | challengeId, code, deviceId | 200 accessToken, refreshToken, expiresIn, accountId |
| POST /v1/auth/refresh | refreshToken, deviceId, operationId | 200 rotated token pair |
| POST /v1/auth/logout | authenticated session | 204 |
| GET /v1/me/sessions | bearer | 200 session list (id, device label, createdAt, lastSeenAt, current) |
| DELETE /v1/me/sessions/{id} | bearer, recent authentication | 204 |
| POST /v1/me/import/preview | bearer, counts and selected categories only | 200 previewId, conflicts, expiresAt |
| POST /v1/me/import/commit | bearer, previewId, operationId, selected records | 200 accepted/rejected/conflicts |
## OTP
Proposed defaults: six digits cryptographically random, 10-minute lifetime, five attempts per challenge, resend cooldown 60 seconds. New challenge invalidates previous code for same identity and purpose. Store keyed digest only; never log code/email/token. Atomic verify-and-consume. Generic initiation response independent of account existence; rate limits by identity, network and device with privacy-preserving keys; abuse thresholds require security review. Failed verification returns generic invalid_or_expired; 429 with Retry-After for throttling. Email delivery failure does not expose account existence. Successful verification creates account only after explicit cloud terms acceptance; otherwise issue short-lived pending enrollment credential (contract expansion required).
## Sessions
Access token proposed lifetime 10 minutes, refresh inactivity 30 days and absolute 90 days. Rotate refresh on use; store digest, session family, device binding, expiry and revocation. Reuse outside exact idempotent retry revokes family. Client serializes refresh; server may replay encrypted original result for exact operationId/device/token digest within 30 seconds; otherwise require sign-in. Never store tokens in logs, URLs or unprotected preferences. Revocation checked for every sensitive operation; logout revokes current family. Account deletion revokes all families. Recent authentication proposed <=10 minutes for deletion, export and remote session revocation. Offline session expiry does not prevent local tasks or disabling restrictions; cloud writes queued only with valid consent and reauthenticated before upload.
## Guest import
Preview counts and categories without uploading journal text. Explicit opt-in per category; journal excluded by default. Preserve original IDs where possible; conflicts never silently overwrite. If active program exists on both sides require user choice; no automatic merge. Import transaction idempotent; partial rejection reported per item. Guest workspace retained until user explicitly chooses deletion. Signing out offers separate local retention/deletion choice and clears account credentials; never exposes account data to another guest or account. Restrictions remain device-local and never imported as active rules.
## Authorization
All private resources scoped to authenticated account; foreign ID returns 404. Public catalog exposes approved unexpired content only. Admin identity separate; MFA and role-based access mandatory. No admin journal access by default. Consent checked independently of authentication. Deny by default. No remote activation of restrictions.
## Errors and tests
401 invalid/expired session; 403 consent or recent authentication required; 404 foreign resource; 409 stale revision/import conflict; 422 invalid input; 429 throttled; 503 temporary dependency failure. AUTH-01 enumeration resistance; 02 expired OTP; 03 concurrent verify; 04 attempt exhaustion; 05 resend invalidation; 06 refresh rotation; 07 exact retry; 08 replay revocation; 09 foreign resource; 10 revoked device; 11 offline logout; 12 guest import decline; 13 conflicting enrollment; 14 journal excluded; 15 account switch isolation; 16 deletion revokes sessions; 17 consent revoked during queued upload; 18 local emergency override without token.
## Outstanding
OpenAPI integration, concrete pending-enrollment credential schema, delivery provider, threat-model review, retention and rate-limit tuning. No implementation or security validation claimed.
