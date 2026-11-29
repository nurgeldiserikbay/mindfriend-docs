# 35. Nonfunctional requirements
Proposed measurable targets, not observed performance.
| ID | Requirement | Acceptance |
|---|---|---|
| NFR01 | Local cold launch p95 <= 3s | 30 runs on agreed baseline Android device |
| NFR02 | Local task action p95 <= 300ms | 100 actions with 10000 synthetic records |
| NFR03 | API p95 <= 500ms excluding AI/export | 20 requests/s for 15 min on staging |
| NFR04 | Cloud availability target 99.5% monthly | Synthetic monitoring, documented exclusions |
| NFR05 | Core offline functions | Airplane mode, restart, task history and override |
| NFR06 | Accessibility | WCAG AA target, TalkBack, 200% text, 48dp targets |
| NFR07 | Localization | RU/KK/EN, no missing keys, locale-aware dates/plurals |
| NFR08 | Privacy | No sensitive data in telemetry, crash reports or backups |
| NFR09 | Recovery | Restore drill meets approved RPO/RTO |
| NFR10 | Battery | No continuous polling; compare 24h idle with baseline |
| NFR11 | Compatibility | Android device/OS matrix defined by feasibility spike |
| NFR12 | Reliability | No duplicate task events after retry/restart |
## Measurement rules
Use synthetic fixtures, record device, OS, build, dataset, network and sample count. Report p50/p95 and errors; no claim of passing without raw evidence. AI and export measured separately; timeout and cancellation visible. Battery threshold, supported devices and workload targets require pilot confirmation.
## Localization
Stable message keys; no concatenated sentences; ICU plurals; fallback only for ordinary UI, never unreviewed clinical/safety content. Review RU, KK and EN independently. Locale change preserves task identity and history. Safety resources selected by explicit region, not language. Pseudolocalization and native speaker review required.
