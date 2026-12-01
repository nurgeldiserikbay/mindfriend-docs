# 23. Deterministic engine specification
Draft normative supplement to 03-engine and 20-product-rules. Product defaults require owner approval; no clinical thresholds.
## Inputs and invariants
Enrollment lifecycle, safety_hold boolean, pinned content version, local timezone, availability windows, quiet hours, user task cap 0..3 (default 1), current stage, card cursor, explicit decisions. One active primary enrollment. No AI dependency. Every mutation carries operation_id and expected revision; identical retries return prior result; conflicting payload returns conflict.
## Daily generation
At local date change or explicit schedule edit, reconcile future occurrences only. If paused/stopped/completed, cap=0, content revoked, or safety_hold: generate none. Baseline: optional observation only. Otherwise choose next unoffered card in current stage; at most one new card/day; repeats explicitly requested count toward cap. Intersect availability with waking hours and quiet hours; if no suitable window, show unscheduled optional task, no notification. Never backfill missed dates. Unique key enrollment/card/sequence; generation transaction prevents duplicates. Historical events immutable. Stage boundary requires explicit transition acceptance; declined transition permits repeat or pause, not forced advance.
## Time
Persist intended local date/time, IANA zone, resolved UTC instant, offset and rule revision. Nonexistent DST time: first valid instant within permitted window, else unscheduled. Ambiguous time: earlier offset, one occurrence only. Timezone change: preview future schedule; accepted changes cancel/recreate future notifications only; no duplicate daily card on repeated date. Overnight windows split at midnight. Device clock rollback cannot regenerate completed occurrences. Server timestamps never override local intent silently.
## Task transitions
planned → in_progress/done/skipped/cancelled; in_progress → done/skipped/cancelled. Expired is derived after window ends; late completion allowed with explicit confirmation and actual completion date; preserve original scheduled date. Reschedule retains occurrence ID, increments revision, cancels old notification; no duplicate denominator. Terminal correction is explicit append-only correction event, not deletion; recompute projection. Stop/pause cancels future occurrences; resume generates future only.
## Adaptation
Weekly review after seven local dates from start or previous review, optional. Inputs (derivation and signal definition in 54): user burden low/medium/high/unknown, wellbeing better/same/worse/unknown, explicit safety signal, user preference, measurement coverage. Priority: explicit danger → SOS and safety hold; hold → no escalation; high burden or worse → propose reduce/pause; unknown or inadequate coverage → keep or optional check-in; user requests easier → reduce; otherwise offer keep, repeat or maintenance. No automatic increases. A proposal contains base revision, rationale codes, exact patch, expiry (next review or plan edit), accept/reject. Accept validates current safety and consent; stale returns conflict. No response leaves plan unchanged. Safety hold release requires explicit user action and appropriate safety review rules; never infer safety from inactivity.
## Progress
Completion denominator = unique ended occurrences done/skipped/expired, excluding cancelled and future; numerator done; zero denominator = null. Rescheduled occurrence belongs to final scheduled date, historical events preserved. Screen-time daily totals require same app set and measurement source; partial days excluded from comparative mean and reported separately. Baseline/current comparison requires at least 4 fully observed days in each seven-day window (proposed display-quality rule, not medical threshold). Baseline zero → absolute difference only. Percent change = (current-baseline)/baseline*100; label direction, no recovery score. Manual and OS series separate. Missing != zero. Goal edit starts new comparison segment; never rewrite past metrics.
## Notification policy
Opt-in, max two coaching reminders/day default; quiet hours respected; no catch-up burst; dedup occurrence/revision/type. SOS and restriction override do not depend on notifications.
## Test vectors
| ID | Input | Expected |
|---|---|---|
| ENG-01 | cap 0 | no new task |
| ENG-02 | duplicate generator calls | one occurrence |
| ENG-03 | stage boundary declined | no next-stage card |
| ENG-04 | DST gap outside permitted window | unscheduled |
| ENG-05 | DST overlap | one earlier-offset occurrence |
| ENG-06 | pause then resume after 5 days | no backlog |
| ENG-07 | 2 done, 1 skipped, 1 cancelled | 2/3 |
| ENG-08 | no ended tasks | null |
| ENG-09 | baseline 0 | no percent |
| ENG-10 | 3 observed days | no comparative percent |
| ENG-11 | worse wellbeing and goal met | reduce/pause proposal |
| ENG-12 | stale proposal | conflict, unchanged plan |
| ENG-13 | safety signal | SOS, hold, no escalation |
| ENG-14 | revoked content offline then sync | suspend future affected tasks on discovery |
| ENG-15 | clock rollback | no duplicate |
| ENG-16 | reschedule twice | one occurrence and active reminder |
| ENG-17 | correction after completion | append event and recompute |
| ENG-18 | permission denied | manual mode, no fabricated usage |

## Observation validation fixtures
OBS-01 missing coverage with numeric value rejected; OBS-02 full/partial coverage with null rejected; OBS-03 negative screen-time rejected; OBS-04 screen-time beyond actual local-day duration rejected (DST aware); OBS-05 invalid local date/timezone rejected; OBS-06 manual and OS sources remain separate; OBS-07 changed scope hash starts separate comparison; OBS-08 duplicate operation idempotent, changed payload conflicts; OBS-09 stale revision rejected; OBS-10 permission denied does not create zero observation. Units and bounds for other metrics must be defined in approved metric registry before accepting them.
