# 20. Product scope and business rules
Status: draft for owner review. Extends 01-product and 03-engine; where ambiguous, these rules are proposed resolutions, not clinical recommendations.

## Scope
Adults 18+, Android-first, RU/KK/EN. Five MVP programs: digital habits, procrastination, focus, daily routine, everyday stress. No diagnosis, treatment claims, substance withdrawal plans, eating restriction, clinical sleep restriction, third-party monitoring or parental control. Local guest mode is primary; cloud and AI optional. No ads. Essential safety functions free.

## Rules
| ID | Rule | Acceptance |
|---|---|---|
| BR-01 | Age eligibility self-declared; under 18 cannot enroll | Show neutral exit and appropriate help; do not retain birth date |
| BR-02 | One active primary program in MVP | Second enrollment offers pause or stop of first, never silently replaces it |
| BR-03 | Goals are user-defined, editable and optional numeric targets | No mandatory abstinence or zero screen time |
| BR-04 | Baseline defaults to seven calendar days; user may skip | Missing baseline disables comparative claims, not tasks |
| BR-05 | Daily plan defaults to one task, maximum three | User can reduce to zero; no automatic increase |
| BR-06 | Tasks have explicit done, skip, cancel, reschedule | No punishment; no duplicate completion |
| BR-07 | Weekly review is optional | No response leaves plan unchanged |
| BR-08 | Adaptation requires explicit acceptance | Stale proposal rejected if plan version changed |
| BR-09 | Safety hold prevents escalation | Pause, reduce or stop always possible |
| BR-10 | Restrictions are independent of task completion | No punishment-based blocking |
| BR-11 | Restriction consent is device-specific | Sync cannot activate a blocker on another device |
| BR-12 | Stop program cancels future tasks and its linked restrictions | Historical data retained unless user deletes it |
| BR-13 | Pause stops new tasks and linked restrictions | Resume requires confirmation; no backlog |
| BR-14 | Permission revoked or capability unavailable | Fail-open; show manual alternative |
| BR-15 | User can disable all restrictions offline | No authentication, payment or AI dependency |
| BR-16 | Notification opt-in, quiet hours, max two coaching reminders/day by default | No catch-up notification bursts |
| BR-17 | Journal local by default | Separate consent for sync and AI context |
| BR-18 | No-data is distinct from zero | Show source, coverage and period |
| BR-19 | Account deletion must not silently delete unrelated local guest data | Explain local/cloud scope and offer both |
| BR-20 | Safety help is available from all primary screens | Offline resources, no subscription |
| BR-21 | Published content pinned by version | Revoked content cannot generate new tasks once revocation known |
| BR-22 | AI suggestions cannot mutate state | Deterministic engine validates all proposals |
| BR-23 | Subscription expiry never blocks export, deletion, existing basic plan or safety | Premium features degrade gracefully |
| BR-24 | User can reset baseline deliberately | Preserve historical periods; never rewrite previous results |

## Lifecycle decisions
Enrollment: draft → baseline (optional) → active → maintenance → completed. Pause from baseline/active/maintenance, resume to prior state with fresh schedule; stop is terminal, new enrollment permitted. Safety hold is orthogonal, not a lifecycle state. Completed/ stopped cancel future tasks and linked restrictions. Manual restrictions unrelated to program remain independently manageable. Retired content: suspend affected future tasks, explain and offer reviewed replacement; never silently migrate.

## Conflict priority
Emergency override > revoked consent > safety hold > explicit stop/pause > user accepted plan > scheduler defaults > AI suggestion. A lower priority event cannot override a higher one. Offline changes never re-enable restrictions after explicit disable.

## Example
User selects digital habits, skips baseline, chooses a ten-minute alternative activity and one evening reminder. App creates one optional task. User skips it, so no penalty or increased restriction occurs. Weekly review offers keep/reduce/change. User pauses; future tasks and linked restrictions stop immediately. Resume creates future occurrences only.

## Traceability
BR-01–05 → FR-01–05; BR-06–09 → FR-06/10/11; BR-10–16 → FR-05/08/14; BR-17–19 → FR-09/10/15; BR-20–24 → FR-12–16. Tests: AT-01–18 in 11-acceptance-tests; dedicated BR tests required before acceptance.

## Open decisions
Owner approval: age, single active program, reminder defaults, baseline length, subscription scope, working name. Clinical reviewer approves content and safety criteria; legal reviewer approves privacy and product classification. Platform spike validates restriction capabilities. These defaults are product hypotheses, not medical thresholds.

## Business-rule acceptance index
Each case is a required specification test, not execution evidence. Proposed product defaults remain subject to owner approval.
| Case | Rule | Expected behavior |
|---|---|---|
| BR-T01 | BR-01 | Underage declaration rejects enrollment without retaining birth date |
| BR-T02 | BR-02 | Second primary enrollment cannot silently replace first |
| BR-T03 | BR-03 | Goal may be absent or edited without forced abstinence |
| BR-T04 | BR-04 | Skipped baseline permits tasks but suppresses comparison |
| BR-T05 | BR-05 | Cap zero suppresses future tasks; cap above three rejected |
| BR-T06 | BR-06 | Duplicate completion has one effect; skip has no penalty |
| BR-T07 | BR-07 | Ignored weekly review leaves plan unchanged |
| BR-T08 | BR-08 | Stale adaptation acceptance conflicts |
| BR-T09 | BR-09 | Active hold prevents escalation and new coaching; release leaves paused |
| BR-T10 | BR-10 | Missed task never activates restriction |
| BR-T11 | BR-11 | Second device never inherits active enforcement |
| BR-T12 | BR-12 | Stop cancels future tasks and linked restrictions |
| BR-T13 | BR-13 | Pause/resume creates no backlog |
| BR-T14 | BR-14 | Permission loss disables enforcement and offers manual mode |
| BR-T15 | BR-15 | Offline disable works without auth or payment |
| BR-T16 | BR-16 | Quiet hours and reminder cap respected without catch-up |
| BR-T17 | BR-17 | Journal sync and AI consent independent and off by default |
| BR-T18 | BR-18 | Missing observation never displayed as zero |
| BR-T19 | BR-19 | Cloud deletion preserves independent guest workspace |
| BR-T20 | BR-20 | Offline support reachable without subscription |
| BR-T21 | BR-21 | Known revoked content cannot generate tasks |
| BR-T22 | BR-22 | AI output cannot mutate plan or restriction |
| BR-T23 | BR-23 | Expired subscription preserves basic plan and safety/data rights |
| BR-T24 | BR-24 | Baseline reset preserves historical results |
For BR-09, section 45 governs hold activation/release; for BR-05, section 44 governs at most one new card per local date, with explicit repeats within the daily cap. A hold release never resumes coaching or enforcement. No proposed cap or baseline duration is a medical threshold.
