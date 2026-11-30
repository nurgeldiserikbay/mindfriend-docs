# 30. Mobile UX screen specification
Draft; Android-first, RU/KK/EN, no clinical claims. Navigation: Today, Programs, Progress, Settings; Calendar from Today; quick support and restriction override accessible globally when relevant. Guest entry never gated by login. Back preserves unsaved input only in memory unless user explicitly saves. No streak loss, shame copy or forced engagement.

| ID | Screen | Primary controls | Exceptional state |
|---|---|---|---|
| U01 | Welcome | Continue locally; sign in optional | No network: local entry remains |
| U02 | Eligibility and boundaries | Confirm adult status and self-help scope | Underage: neutral exit; no enrollment |
| U03 | Goal selection | Select program and personal goal | No selection: browse or exit |
| U04 | Baseline | Start observation or skip | Missing permission: manual mode |
| U05 | Today | Next optional task, schedule, quick support | No tasks: rest or choose optional activity |
| U06 | Exercise | Read steps, start, complete, skip, stop | Revoked content: unavailable with explanation |
| U07 | Calendar | Day/week, move future task, edit availability | No valid slot: unscheduled |
| U08 | Check-in | Optional burden and wellbeing input | Skip without penalty |
| U09 | Progress | Period, source, coverage, task completion | Insufficient data: no comparative percentage |
| U10 | Program review | Keep, simplify, repeat, pause, maintenance | Stale proposal: refresh, no silent application |
| U11 | Program management | Pause/resume/stop, confirm consequences | Existing enrollment: choose explicitly |
| U12 | Restrictions | Capability, selected apps, schedule, preview | Unsupported: reminder only |
| U13 | Restriction status | Actual verified state, disable all | Disable failure: OS recovery instructions |
| U14 | Journal | Local entry, edit, delete, optional sync consent | Key unavailable: safe recovery, no reset |
| U15 | Quick support | Offline resources, emergency access, exit | Unknown region: choose country; no invented numbers |
| U16 | Settings | Language, timezone, notifications, accessibility | Timezone change: preview |
| U17 | Privacy | Consent by purpose, export, deletion | Offline cloud action: explain pending/not submitted |
| U18 | Account | Email challenge, verify, session management | Expired code: resend; local use remains |
| U19 | Guest import | Category counts, conflict choices, confirmation | Decline: preserve guest workspace |
| U20 | Subscription | Free/premium comparison, restore purchase | Offline entitlement uncertain: preserve essential functions |
| U21 | Content update | Version change, approval status, replacement choice | Expired content: neutral planning only |
| U22 | Optional AI | Consent, approved intents, preview suggestions | Unavailable: deterministic alternatives |

## Shared screen states
Every data screen supports initial, loading (only actual asynchronous operation), ready, empty, offline, recoverable error, permission denied, stale data and unavailable as applicable. Local tasks never wait for cloud. Error copy explains what happened, whether data saved, and next action. Destructive actions require scope preview and confirmation; emergency disable never requires confirmation. No optimistic claim of successful OS enforcement or server deletion.
## Design system
Semantic colors surface/text/accent/error; no color-only status. Default 16sp body, 24sp heading, 48dp minimum touch target, 8dp spacing grid; support system font scaling and dark mode. Contrast WCAG AA target, TalkBack labels, logical focus, reduced motion, no flashing, charts have textual equivalent. Localized dates, plural rules and flexible text wrapping. Avoid clinical scores and red/green judgment of user behavior. All proposed tokens subject to usability review.
## Navigation acceptance
UX01 guest offline entry; UX02 underage exit; UX03 skip baseline; UX04 skip exercise; UX05 no data; UX06 stale proposal; UX07 disable offline; UX08 unsupported restriction; UX09 account switch; UX10 consent revoke; UX11 large text; UX12 screen reader; UX13 reduced motion; UX14 all locales; UX15 no purchase gate on safety; UX16 unsaved input; UX17 timezone preview; UX18 revoked content. Interactive prototype and visual validation remain pending.

## Final exceptional flows
U02: adult confirmation is explicit; declining exits enrollment without creating cloud account. U04: permission denial or skip leaves baseline unknown, not zero. U06: stop/skip immediately available; no forced timer completion; revoked card cannot start. U10: show exact proposed patch and reason in neutral language, accept/reject separately; stale response retains current plan. U11/U15: show safety hold status, dedicated release confirmation, then separate resume; never require declaration of safety. U12/U13: preview exact apps, expiry and actual capability; reminder-only until enforcement validated; disable globally without confirmation, show verified result or OS recovery steps. U17: distinguish local deletion from pending cloud deletion, show no success before acknowledgement. U19: preview conflicts and categories, preserve guest data on decline. U09: show coverage and missing days explicitly. These are normative interaction requirements, not browser/device validation.

## Screen transition acceptance supplement
| ID | Entry and action | Required destination / state |
|---|---|---|
| UX19 | U01 local entry offline | U02 then U03; no auth request |
| UX20 | U03 existing primary program | U11 explicit pause/stop choice; cancel preserves original |
| UX21 | U05 task selected then U06 skip | U05 updated once; no restriction change |
| UX22 | U10 proposal conflicts | U10 current plan and refresh option; no automatic retry |
| UX23 | U15 hold release confirmed | U11 paused; separate resume; restrictions remain off |
| UX24 | U13 disable from any relevant screen | Verified disabled state or OS recovery guidance; no confirmation |
| UX25 | U17 export requested | Pending/completed/failed/expired status; recent auth before token issuance |
| UX26 | U17 download interrupted | New token required; no reusable storage link |
| UX27 | U17 cloud deletion confirmed offline | Not submitted; local scope unchanged; explicit retry |
| UX28 | U18 verification requires enrollment | Explicit terms acceptance before cloud account creation; decline preserves guest |
| UX29 | U19 import conflict or decline | Guest workspace preserved; no silent merge |
| UX30 | U20 entitlement expires | Basic plan, support, export and deletion remain reachable |
| UX31 | U22 AI unavailable or consent withdrawn | Deterministic local alternative; no state mutation |
| UX32 | U09 insufficient observations | Unknown coverage shown; no zero-improvement claim |
For each transition verify back navigation, focus restoration, localized error text and duplicate taps. Test at 360dp and tablet width, system font scaling, TalkBack and offline mode. These are specification cases; browser navigation smoke tests do not establish these behaviors. See 20,27,38,44–46,50,51 for normative transaction and safety rules.

## Screen-to-API inventory
All HTTP operations below are optional cloud paths except explicit cloud account/data actions. Local guest flows never depend on HTTP. Paths checked against current OpenAPI inventory; payload and authorization semantics remain governed by contracts.
| Screens | Local responsibility | Cloud operations |
|---|---|---|
| U01–U02 | Local eligibility and guest entry | No mandatory HTTP |
| U03–U04 | Local catalog, goals and baseline | GET /programs; POST /enrollments; POST /observations; POST /sync |
| U05–U07 | Local task engine and calendar | GET /tasks; POST /tasks/{id}/events |
| U08–U09 | Local check-in and analytics | POST /check-ins; POST /observations; POST /sync |
| U10 | Local deterministic review | GET /reviews; GET /proposals; POST /proposals/{id}/decision |
| U11 | Local lifecycle | PATCH /enrollments/{id}; POST /enrollments/{id}/safety-hold/release |
| U12–U13 | Device-only restriction control | No remote enforcement endpoint |
| U14 | Local encrypted journal | POST /sync only with journal consent |
| U15 | Offline support and hold | POST /enrollments/{id}/safety-hold/activate; release via dedicated flow |
| U16 | Local settings | No mandatory HTTP |
| U17 | Privacy and data rights | POST /consents; POST /me/export; GET /me/export/{id}; POST /me/export/{id}/download; POST /me/export/{id}/redeem; DELETE /me |
| U18 | Optional cloud account | POST /auth/challenges; POST /auth/verify; POST /auth/enroll; POST /auth/refresh; POST /auth/logout; GET /me/sessions; DELETE /me/sessions/{id} |
| U19 | Explicit guest import | POST /me/import/preview; POST /me/import/commit |
| U20 | Entitlement display | Billing provider contract pending; no invented API |
| U21 | Verified content update | GET /programs/{id}/versions/{version} |
| U22 | Optional AI | POST /ai/suggest |
POST /sync/snapshot and POST /sync are background reconciliation boundaries, not mandatory screen navigation. Billing entitlement integration remains an explicit unresolved contract; do not invent endpoints. This inventory checks path existence, not full payload compatibility or runtime execution.
