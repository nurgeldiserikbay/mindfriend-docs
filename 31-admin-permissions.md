# 31. Admin action permissions
Draft normative supplement to 29-admin-panel. E editor, R reviewer, P publisher, S security admin, A auditor, H support. All other actions denied. Role combination never bypasses separation of duties.
| Action | Allowed roles | Conditions |
|---|---|---|
| Read draft catalog | E,R,P,A | Assigned scope; auditor read only |
| Create/edit draft | E | New revision invalidates approvals |
| Submit draft | E | Required metadata complete |
| Review clinical evidence | R | Clinical qualification; not author |
| Review license | R | License qualification; not author |
| Review translation | R | Locale qualification; not translator |
| Approve/reject | R | Assigned review type and exact hash |
| Publish | P | All independent approvals current; recent MFA |
| Retire/revoke content | P,S | Reason, recent MFA, audit; revoke cannot be undone |
| Edit safety directory | E | Independent review before publish |
| Manage roles | S | Recent MFA; no self-escalation; second approver |
| Revoke admin sessions | S | Reason and audit |
| Read sanitized audit | A,S | No sensitive payload |
| Read aggregate health | E,R,P,S,A,H | No individual behavioral history |
| Read assigned support ticket | H | User-initiated; minimum metadata |
| Respond to ticket | H | No clinical advice or credential requests |
| Export aggregate metrics | A | Approved privacy threshold and audit |
| Read private journal / alter progress / remote blocker | None | No endpoint |
## Enforcement
Server checks active admin session, MFA, role, assignment, resource revision and separation of duties for each action. UI hiding is not authorization. Concurrent publish and revoke serialized by content ID; revoked hash cannot publish. Role changes revoke affected sessions. No shared admin accounts. Bootstrap initial security admins via documented out-of-band process; no public registration. Audit failed privileged attempts without secrets.
## Tests
PERM01 every role/action pair positive and negative; PERM02 multi-role self-approval denied; PERM03 stale hash; PERM04 revoked session; PERM05 concurrent publish/revoke; PERM06 self-escalation; PERM07 support cross-ticket access; PERM08 audit export redaction. MFA recovery and admin API schemas pending.
