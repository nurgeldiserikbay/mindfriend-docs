# 07. MASTER CHECKLIST
**Важно:** подготовленные документы не означают реализованный код или проверенную клиническую эффективность. Не считать процент готовности разработки по количеству файлов.

## Gate 0 — исследование
- [x] Проект продукта и PRD.
- [x] Черновик клинических методов/реестра источников (НЕ экспертное одобрение).
- [x] Проектные ERD, API таблицы, risk register, acceptance scenarios.
- [x] Архитектурный проект, user flows и правила AI safety.
- [ ] Утверждение названия, целевой аудитории и scope.
- [ ] Независимая психологическая экспертиза, лицензии/переводы.
- [ ] Юридическая проверка (KZ/GDPR/store/health claims).
- [x] Формальная спецификация OpenAPI 3.1 и machine validation (draft; CI evidence below).
- [ ] UI-прототип, UX usability и accessibility audit.
- [ ] Android/iOS permissions and blocker spike с устройствами.

## Gate 1 — локальный MVP
- [ ] Flutter app shell, onboarding и guest mode.
- [ ] Локальные immutable программы и упражнения.
- [ ] Task scheduler + states + idempotent events + DST.
- [ ] Journal, check-ins, weekly review, адаптация с подтверждением.
- [ ] Offline SOS, notifications, локальная privacy.
- [ ] Unit/widget/integration accessibility tests.

## Gate 2 — digital habits
- [ ] Android usage access и статистика с coverage.
- [ ] Проверка разрешенного OS механизма ограничений.
- [ ] Отмена мгновенно/офлайн, bypass для emergency, fail-open.
- [ ] OEM/version/device tests; iOS отдельный entitlement gate.

## Gate 3 — облако/контент
- [ ] Auth/session, owner isolation, optional sync.
- [ ] Tombstone deletion, consent revoke, export.
- [ ] Admin clinical review + audit; migration tests.
- [ ] AI gateway optional, no privileged actions, red-team eval.

## Gate 4 — пилот/релиз
- [ ] Expert-approved content, license clearance.
- [ ] External legal/privacy review and incident response.
- [ ] Human pilot and adverse effects monitoring.
- [ ] Store compliance, multilingual/accessibility QA.
- [ ] No critical issues, release owner approval and rollback.

## Evidence
Ссылки на GitHub PR/коммит, CI run, артефакты device tests, reviewer sign-off, legal sign-off обязательны перед отметкой `[x]` для реализации или release gate. Контрольные сценарии — [11-acceptance-tests.md](11-acceptance-tests.md).

## Documentation handoff checkpoint
- [x] Draft OpenAPI user/admin contracts and reference PostgreSQL/SQLite DDL exist.
- [x] Draft 60 exercise cards and individual evidence mapping exist.
- [x] Explicit scenario references for FR-01 through FR-16 exist (semantic audit pending).
- [x] Mobile/admin screen specifications and HTML prototypes exist.
- [x] Staged agent handoff in AGENTS.md.
- [x] Confirm CI results at pinned commit; fix failures and validate existing negative fixtures: [run 46293551716](https://github.com/nurgeldiserikbay/mindfriend-docs/actions/runs/46293551716), commit `036c5d2c83b5783bffe2be7fd1be409404dc13b5`. New changes require revalidation.
- [ ] Verify exact traceability IDs and cross-document consistency (36,39).
- [ ] Validate prototype flows and accessibility; resolve placeholders.
- [ ] Complete executable privilege grants, worker leases, sync/hold persistence and retention decisions.
- [ ] Owner accepts ADRs and weighted gates in 19 with evidence.
- [ ] Independent clinical/legal/locale/device approvals before relevant release.
Documentation presence is not gate acceptance; all implementation gates remain open until actual evidence. Earlier approximate percentages are not formal gate scores.

## Final handoff inventory — 2026-11-30
- [x] 24 business rules with individual acceptance cases (20).
- [x] 22 mobile screens, 32 UX scenarios and screen/API inventory (30).
- [x] Updated threat coverage and optional billing boundary (33,32).
- [x] Dependency-ordered 16-task implementation backlog (12).
- [x] Agent instructions cover documents 01–55 (AGENTS).
- [x] Explicit FR scenario mapping and cloud supplements (39); semantic completeness remains subject to reviewer verification.
- [ ] Owner approves scope and proposed ADRs; independent reviews remain open.
- [ ] Execute application tests, privileged functions, recovery drills and device/accessibility checks during implementation.
- [ ] Approve billing provider, pricing and retention before enabling paid flows.
Latest observed CI: [run 46373133073](https://github.com/nurgeldiserikbay/mindfriend-docs/actions/runs/46373133073), commit `6fe1924d1fe3d994c5d0eb4c4cee2e9b48e7f8b7`, conclusion success. This is a baseline record, not validation of subsequent commits.
Start with S0-01 in 12; do not mark Gate 1–4 complete on documentation evidence. Synthetic local development may proceed where no unresolved decision affects the slice. Public release and affected features remain blocked until their respective gates are accepted.

## Review remediation — 2026-12-01
- [x] Explicit danger signal defined (54 SIG-A/SIG-B); proposed ADR-21, owner and clinical review pending.
- [x] Single local hold authority `safety_control`, explicit pause on activation, hold without enrollment (54); proposed ADR-22.
- [x] Weekly review inputs `perceived_burden`/`wellbeing_change` added to 52, OpenAPI, SQLite, PostgreSQL with fixtures (54); proposed ADR-23.
- [x] Offline crisis resource package and SQLite table specified (55); all contacts pending verification.
- [x] Completion artifacts moved to encrypted journal (22); reminder mode defined (25); 1-task/day wording aligned (01,03,04); 10 marked as non-authoritative.
- [ ] Owner approves ADR-21–23 and the local-core ADR subset; clinical reviewer approves signal and resource copy; verified crisis contacts recorded.
Contract checks run locally on this branch: validate_contracts.py PASS (incl. 8 new fixtures); PostgreSQL 16 user/admin/invariants/grants PASS. CI run on the PR is the authoritative evidence.
