# 44. Personalization contract
Draft normative supplement to 20 and 23. No new clinical programs, diagnostic scoring or autonomous AI.
## Inputs
Explicit user-selected primary program, task cap 0..3, availability, quiet hours, preferred duration, current stage, pinned approved locale/version, accessibility preferences, optional burden/wellbeing check-in (`perceived_burden`, `wellbeing_change`, mapping in 54) and explicit safety signal (SIG-A/SIG-B in 54). Missing input remains unknown. Do not infer mental illness, addiction severity or safety from usage, journal, missed tasks or demographic attributes. Journal and AI are not engine inputs.
## Decision order
1. Emergency override disables restrictions independently of scheduling. Revoked consent disables corresponding data processing; local manual mode remains available.
2. Explicit danger routes to quick support and sets safety hold. Hold prevents new coaching tasks and escalation; no inference of recovery. Release follows explicit user action and safety rules.
3. Stopped, paused, completed, revoked content or cap zero: no new tasks. Baseline: optional observation only.
4. Active/maintenance: choose next unoffered approved card in current stage, at most one new card per local date. Explicit repeat requests count toward cap; do not substitute an unapproved card. If no suitable card, show no new task.
5. Shorten duration within card's safe bounds on explicit preference; if incompatible offer skip or rest. Never shorten sleep opportunity or block essential communication.
6. Resolve availability per 23; no valid window means optional unscheduled task without notification.
## Weekly review
Danger > hold > high burden or worse wellbeing > explicit easier preference > unknown/inadequate coverage > keep/repeat/maintenance. High burden or worse proposes reduce/pause even if goal met. Unknown never causes escalation. User can always directly reduce cap or pause. No automatic increase; explicit user edit remains bounded by cap and card constraints. No response means unchanged. Stage advancement requires separate confirmation.
Proposal: id, enrollmentId, baseRevision, reasonCodes, exact patch, expiresAt, status. Reason codes SAFETY_HOLD, HIGH_BURDEN, WORSE_WELLBEING, USER_EASIER, UNKNOWN_INPUT, LOW_COVERAGE, USER_REPEAT, STAGE_READY, KEEP. Never expose diagnostic interpretation. Accept atomically rechecks revision, expiry, current consent, hold and content availability; stale returns conflict. No proposal can activate restrictions.
## Acceptance vectors
| ID | Input | Expected |
|---|---|---|
| PER-01 | No account or AI | Same deterministic selection |
| PER-02 | Missing check-in | No escalation |
| PER-03 | Goal met, high burden | Reduce/pause proposal |
| PER-04 | Explicit danger, cap 3 | Hold, SOS, no new task |
| PER-05 | Cap changed to zero | No new task, reconcile future only |
| PER-06 | Revoked card version | No new affected card |
| PER-07 | Stage complete, no confirmation | No next-stage card |
| PER-08 | No availability | Unscheduled optional card |
| PER-09 | Repeat plus new card exceeds cap | Reject excess, preserve prior schedule |
| PER-10 | Proposal accepted after plan edit | Conflict |
| PER-11 | AI recommends restriction | No mutation |
| PER-12 | User requests shorter sleep | Reject unsafe change, offer neutral alternative |
| PER-13 | Same inputs and revision | Same selection and rationale |
| PER-14 | Journal consent revoked | No change to engine inputs |
All vectors are specification tests, not executed results. API patch schema and exact safety hold release flow require cross-contract audit.
