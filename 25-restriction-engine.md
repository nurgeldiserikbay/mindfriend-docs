# 25. Restriction engine — normative draft
## Capability and authority
Local device only. Capability states unknown, unsupported, available, authorized, revoked, error. Modes off, reminder, OS-enforced (only after policy and device validation). No remote activation, accessibility workaround, uninstall prevention or blocking essential communication. Unknown capability defaults to reminder or off.
## Rule model
id UUID, device_id, optional enrollment_id, app identifiers selected by user, timezone, weekday windows, mode, enabled, consent_revision, rule_revision, expires_at. No indefinite enforced rule: proposed maximum authorization period seven days, renewable explicitly. No automatic extension. Store local only; cloud may store non-actionable preferences with consent.
## State machine
draft → preview → authorized → scheduled → active → ended. From any state disable → disabled; permission loss → revoked; adapter error → failed_open. Disabled/revoked/failed_open require fresh explicit authorization, never background reactivation. Pause/stop enrollment disables linked rules only. Emergency override disables all rules, including overlapping ones.
## Evaluation
At each boundary or app resume: check global disable epoch, consent, capability, expiry, linked enrollment status, protected app list, then local window. Any unknown or failed check means no enforcement. Overlapping authorized windows union only for identical app targets; never add apps or extend expiry. Midnight windows split by local date. DST gap/overlap follows 23-engine. Timezone change suspends enforcement until user confirms preview. Clock rollback or uncertain expiry fails open.
## Adapter contract
capabilities() returns supported modes and reason; preview(rule) returns exact scope; authorize(rule, consent) requires user gesture; reconcile(snapshot) applies only current revision; disableAll(epoch) removes all enforcement; inspect() reports actual state. UI must distinguish requested and verified state. On failed disable, show OS-native removal instructions and do not claim success; adapter must use OS-supported bounded expiry where available. Strict mode unavailable if safe recovery cannot be demonstrated.
## Protected access
Never target system settings, emergency calling, phone, essential authentication or the helper app. User can exempt other essential apps. Unknown app identity cannot be enforced. No content-level blocking inside third-party apps promised.
## Tests
R01 unsupported → reminder; R02 denied → off; R03 revoked during window → release; R04 overlapping rules → global override releases all; R05 offline disable; R06 stale sync cannot reactivate; R07 reboot/kill recovery; R08 clock rollback; R09 timezone change; R10 expiry; R11 protected app rejected; R12 adapter disable failure honest status; R13 pause linked rule only; R14 subscription expiry no safety impact; R15 content revocation; R16 no OS permission request without user action.
## Release blocker
Real-device evidence and store policy review required for enforced mode. Until then ship only reminders. Seven-day authorization is a proposed product default, not a medical recommendation.
