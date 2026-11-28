# 29. Administration panel
Draft; cloud-only, separate admin origin and identity, MFA mandatory. No access to private journals or individual behavioral histories by default.
## Roles
Editor creates draft content and translations; reviewer approves/rejects assigned content but cannot approve own changes; publisher releases approved immutable packages; security admin manages roles and revocations; auditor read-only sanitized audit; support handles user-initiated tickets with minimal metadata. Deny all unlisted permissions. Role changes require recent MFA and audit.
## Screens
A01 sign-in/MFA; A02 dashboard with aggregate operational counts; A03 program catalog; A04 exercise editor; A05 translation comparison; A06 evidence and risk review; A07 approval queue; A08 release preview and publish; A09 emergency content revocation; A10 safety resource directory; A11 role management; A12 audit search; A13 support tickets; A14 service health.
## Workflow
Draft → submitted → in_review → approved/rejected → published → retired/revoked. Any edit after submission creates new revision and invalidates approvals. Publication requires independent clinical, license and locale review, content hash match, unexpired approvals and valid safety resources. Publish transaction creates immutable signed manifest. Rollback is new manifest pointing to still-approved version; never reactivate revoked content. Emergency revoke immediately removes from online catalog and issues signed revocation; offline clients act on discovery or expiry.
## Security
No impersonation, remote restriction controls, direct edits to user progress or unrestricted database exports. Support cannot request passwords, OTP or journal content. Audit actor, action, target, timestamp, reason, outcome; redact sensitive payload. Session timeout and MFA recovery require security review. Export aggregate metrics only with privacy threshold approved before launch.
## Acceptance
ADM01 editor cannot self-approve; ADM02 stale approval rejected; ADM03 missing locale approval blocks publication; ADM04 revoked version cannot roll back; ADM05 role escalation denied; ADM06 MFA required; ADM07 audit redaction; ADM08 support cannot read diary; ADM09 no remote blocker endpoint; ADM10 concurrent publish idempotent; ADM11 resource expiry prevents affected release; ADM12 revocation propagation; ADM13 auditor cannot mutate; ADM14 unauthorized export denied.
## Outstanding
Screen wireframes, endpoint schemas, role-permission matrix at action level, MFA recovery procedure, retention and operational SLA. No implementation claimed.
