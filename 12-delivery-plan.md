# 12. Roadmap, ADR и управление рисками
## Architectural decisions
| ADR | Decision | Status |
|---|---|---|
| 001 | Flutter + Android first | Proposed |
| 002 | Offline-first, guest mode | Product requirement |
| 003 | Deterministic safety rules, optional AI | Product requirement |
| 004 | Consent-only limits, fail-open | Product requirement |
| 005 | Docs/mobile/back/admin independent repositories | Proposed |
| 006 | Five non-clinical MVP programs for 18+ | Proposed |

## Vertical slices
1. Foundation: Flutter shell, local models, consent, approved demo content.
2. Daily loop: plan, tasks, events, diary, weekly review, local notifications.
3. Behavior change: methods, user-approved adaptation, timezone & accessibility tests.
4. Digital habits: Android OS permission spike, policy review, usage tracking, optionally compliant limits.
5. Cloud optional: account, sync, admin content workflow, AI gateway.
6. Pilot and release: independent safety, legal, multilingual and store review.

## Risk register
| Risk | Severity | Mitigation |
|---|---|---|
| Unsupported health claims | Critical | Claims registry, clinical sign-off |
| App blocking disallowed by store | High | OS spike and soft fallback |
| Journal data leak | Critical | Local encryption, separate sync consent |
| Harmful restrictions | High | Offline user override, fail-open |
| Excessive tasks | Medium | Tiny plans, pause, no penalty |
| Sync conflict/data resurrection | High | Tombstones, idempotency, tests |
| AI unsafe advice | Critical | No tools, allowlist, red-team |
| Invalid translations | High | Native speaker + clinical review |

## Proposed readiness weighting
Foundation 15%, Daily loop 25%, Behavior engine 20%, Digital habits 15%, Cloud 10%, Release gates 15%. Эти веса — план, НЕ актуальная оценка готовности. Для каждого пункта хранить state not_started/in_progress/blocked/review/accepted и ссылку на evidence. 100% release readiness невозможна без клинических и правовых gate.

## Release conditions
Нет критических дефектов, SOS/disable offline, approval of all active content, legal and store review, privacy audit, pilot monitoring and rollback plan.
## Implementation backlog for coding agents
Execute in AGENTS.md S0–S6 order. Each row is a deliverable, not completed work. Pin documentation commit before implementation; resolve conflicting requirements via ADR.
| Task | Depends on | Deliverable | Acceptance references |
|---|---|---|---|
| S0-01 | none | Owner decisions, contract CI baseline, synthetic fixtures | 19,39,40,49 |
| S1-01 | S0-01 | Flutter shell, localization, accessible navigation | UX01–03, UX11–14 |
| S1-02 | S1-01 | Guest workspace, encrypted local persistence and migrations | 28, L01–L15 |
| S2-01 | S1-02 | Versioned catalog and deterministic scheduler | 21–23, ENG, BR-T01–05 |
| S2-02 | S2-01 | Task transitions, calendar, notifications | 38, IT11–18, BR-T06,16 |
| S2-03 | S2-02 | Journal, observations, progress and weekly review | 44,52, OBS, PER, BR-T07–08,17–18,24 |
| S3-01 | S2-03 | Offline support, durable safety hold and privacy controls | 45, HOLD, UX23 |
| S3-02 | S3-01 | Reminder-only restrictions and device feasibility spike | 25, R01–16, UX24 |
| S4-01 | S3-01 | Optional cloud account and scoped auth functions | 27,47,51, AUTH, PF |
| S4-02 | S4-01 | Consent, import, sync and snapshots | 38,46, SYNC, PRIV |
| S4-03 | S4-02 | Export, deletion, artifact cleanup and recovery | 50,51,53, RET, DR |
| S5-01 | S4-01 | Separate admin database, MFA and content approval | 29,31,37,48, ADM, AA, AF |
| S5-02 | S5-01 | Signed content distribution and revocation | 17,24, SEC07, UX18 |
| S5-03 | S4-03,S5-02 | Optional billing and AI, only after separate approval | 13,32, AI, BILL |
| S6-01 | S3-02 | Local pilot after independent content, legal and device review | 06,14,16,42 |
| S6-02 | S6-01 | Release candidate, accessibility, incident and rollback drills | 11,18,35,53 |
Cloud release additionally requires S4-03 and S5-02 acceptance; optional billing/AI and OS enforcement may remain disabled. S6-01 local pilot must not use unapproved clinical content. Every task requires unit/negative tests, relevant integration evidence, checklist update and exact commit. No real personal data in fixtures. Unresolved external approvals block affected features, not unrelated synthetic local development.
