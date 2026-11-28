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