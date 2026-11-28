# 11. BDD, acceptance tests и Definition of Done
```gherkin
Feature: Offline-first daily plan
 Scenario: Guest user completes a task offline
  Given the app is in guest mode and offline
  When the user marks a planned task done twice
  Then exactly one completion is recorded
  And the day plan persists after restart

Feature: Consent-safe restrictions
 Scenario: User disables all restrictions
  Given voluntary restrictions are active
  When the user taps Disable now
  Then all local restrictions are disabled immediately
  And neither payment, network nor AI is required

Feature: Honest analytics
 Scenario: Usage permission denied
  Given screen-time permission is denied
  When the user opens progress
  Then screen time shows Not enough data
  And zero-minute improvement is not claimed

Feature: Safe adaptation
 Scenario: Wellbeing worsens
  Given the user reports worse wellbeing
  When the weekly review is calculated
  Then task burden and blocking are not automatically increased
  And the user may pause or decline any proposal

Feature: Offline-sync deletion
 Scenario: Old device reconnects after account deletion
  Given account data was deleted and tombstoned
  When an old device submits stale offline changes
  Then deleted data is not restored
```

| ID | Test | Gate |
|---|---|---|
| AT-01 | Guest plan in airplane mode | 1 |
| AT-02 | DST gap/overlap and timezone switch | 1 |
| AT-03 | Duplicate event & optimistic locking | 1/3 |
| AT-04 | Skip, move, cancel without penalty | 1 |
| AT-05 | Worsening wellbeing reduces burden | 1 |
| AT-06 | Missing telemetry ≠ zero improvement | 1 |
| AT-07 | Revoked usage permission → fallback | 2 |
| AT-08 | Kill/reboot/expiry → restrictions fail-open | 2 |
| AT-09 | SOS offline/free | 1 |
| AT-10 | Owner IDOR checks | 3 |
| AT-11 | Revoked consent blocks transfer | 3 |
| AT-12 | Content publication needs independent review | 3 |
| AT-13 | AI injection and unsafe instructions | 3 |
| AT-14 | Screen reader, large text, RU/KK/EN | 4 |
| AT-15 | Deletion and old-device resync | 3 |
| AT-16 | Cloud/AI outage | 1/3 |
| AT-17 | Crisis scenario interrupts normal coaching | 4 |
| AT-18 | Unlicensed or expired content rejected | 4 |

## DoD
Requirement ID, owner, reference, happy+negative+offline paths, test evidence link, accessibility, privacy and clinical review where required. CI: formatting, lint, unit, widget, integration, migrations, dependency & secrets scans, E2E. OS blockers tested on real devices. Не отмечать готовность без evidence.