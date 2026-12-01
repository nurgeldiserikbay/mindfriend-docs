# 52. MVP metric registry
Proposed product defaults, not validated psychological scales. Unknown IDs rejected. No composite health/recovery score.
| ID | Program | Unit / range | Source |
|---|---|---|---|
| screen_minutes | P01 | minutes, 0 to actual local day length | manual/os |
| tasks_started | P02 | integer 0–1000 per local day | manual |
| focus_intervals | P03 | integer 0–1000 per local day | manual |
| routine_events | P04 | integer 0–1000 per local day | manual |
| perceived_control | P01 | integer 0–4 | check-in |
| perceived_difficulty | P02 | integer 0–4 | check-in |
| perceived_fatigue | P03 | integer 0–4 | check-in |
| perceived_rest | P04 | integer 0–4 | check-in |
| perceived_tension | P05 | integer 0–4 | check-in |
| perceived_functioning | P05 | integer 0–4 | check-in |
| perceived_burden | all (weekly review) | integer 0–4 | check-in |
| wellbeing_change | all (weekly review) | integer 0–4: 0 намного хуже … 2 так же … 4 намного лучше | check-in |
Subjective anchors: 0 none/very low, 1 low, 2 medium, 3 high, 4 very high; locale-specific question and anchors require review. Missing is absence of check-in, never zero. No clinical thresholds. Daily count caps are technical validation limits, not recommended goals. Numeric targets optional only for observation metrics, within bounds; screen target max 1440 minutes as nominal goal, actual observation uses DST-aware day length. No automated goal increase.
Observation identity includes date, source, metric, scope hash; timezone snapshot required for day-bound validation. Scope hash derived locally from canonical selected scope, no raw app list sent. Compare only matching scope/source and compatible timezone segments. Check-in correction replaces effective value by revision, not multiple votes. No inferred check-ins from diary or AI.
MET-01 unknown ID; MET-02 invalid source; MET-03 fractional count; MET-04 DST 23/25h bounds; MET-05 rating outside range; MET-06 absent rating not zero; MET-07 changed scope; MET-08 target out of range; MET-09 no clinical score; MET-10 timezone change starts segment.
API/DDL alignment required: Observation currently lacks timezone; CheckIn lacks revision in request (sync baseRevision supplies it); direct correction contract must be reconciled. Owner and clinical/locale review pending.

## Weekly review measures (2026-12-01)
`perceived_burden` и `wellbeing_change` — единственные входы burden/wellbeing для 23/44; отображение в low/medium/high и worse/same/better задано в [54](54-safety-signal-and-hold.md). Добавлены в OpenAPI (CheckIn, CheckInWrite), SQLite и PostgreSQL CHECK; контрактные фикстуры в `scripts/validate_contracts.py`. Это не клиническая шкала; формулировки требуют locale/clinical review. MET-11 обе меры принимают 0–4 и отклоняют 5; MET-12 отсутствие ответа = unknown, не 0.
