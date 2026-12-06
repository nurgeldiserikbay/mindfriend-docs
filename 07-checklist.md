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
- [x] Flutter app shell, onboarding и guest mode. Evidence: front [#1](https://github.com/nurgeldiserikbay/mindfriend-front/pull/1), [#2](https://github.com/nurgeldiserikbay/mindfriend-front/pull/2); host tests only, device spike pending (ADR-24).
- [x] Локальные immutable программы и упражнения (draft content, not clinically approved). Evidence: front [#3](https://github.com/nurgeldiserikbay/mindfriend-front/pull/3).
- [x] Task scheduler + states + idempotent events + DST. Evidence: front [#3](https://github.com/nurgeldiserikbay/mindfriend-front/pull/3), [#4](https://github.com/nurgeldiserikbay/mindfriend-front/pull/4).
- [x] Journal, check-ins, weekly review, адаптация с подтверждением. Evidence: front [#5](https://github.com/nurgeldiserikbay/mindfriend-front/pull/5), [#6](https://github.com/nurgeldiserikbay/mindfriend-front/pull/6); export of artifacts (ART-05) and journal sync consent wait for U17/S4.
- [ ] Offline SOS, notifications, локальная privacy. Partial: generic emergency text without numbers (U15), reminder selection logic without OS scheduling; hold UI, privacy screen and verified resources are S3.
- [ ] Unit/widget/integration accessibility tests. Partial: unit and widget tests (incl. 200% text scale, semantics) run in front CI; device integration and TalkBack audit pending.

## Gate 2 — digital habits
- [ ] Android usage access и статистика с coverage.
- [ ] Проверка разрешенного OS механизма ограничений.
- [ ] Отмена мгновенно/офлайн, bypass для emergency, fail-open.
- [ ] OEM/version/device tests; iOS отдельный entitlement gate.

## Gate 3 — облако/контент
- [ ] Auth/session, owner isolation, optional sync. Partial: back [#1](https://github.com/nurgeldiserikbay/mindfriend-back/pull/1)–[#3](https://github.com/nurgeldiserikbay/mindfriend-back/pull/3), [#6](https://github.com/nurgeldiserikbay/mindfriend-back/pull/6) with PostgreSQL integration tests in CI; not deployed, client not connected, e-mail provider pending.
- [ ] Tombstone deletion, consent revoke, export. Partial: back [#4](https://github.com/nurgeldiserikbay/mindfriend-back/pull/4), [#5](https://github.com/nurgeldiserikbay/mindfriend-back/pull/5) (export, deletion, retention purge, deletion ledger, restore gate); object storage, ledger storage and retention values are owner decisions; restore drill not run on real infrastructure.
- [ ] Admin clinical review + audit; migration tests. Partial: admin [#1](https://github.com/nurgeldiserikbay/mindfriend-admin/pull/1)–[#4](https://github.com/nurgeldiserikbay/mindfriend-admin/pull/4) (WebAuthn sign-in with step-up, dual-control roles and enrollment, content workflow with independent review and publish, signed catalog, audit, web client), back [#7](https://github.com/nurgeldiserikbay/mindfriend-back/pull/7) (signed catalog import, rollback protection), front [#10](https://github.com/nurgeldiserikbay/mindfriend-front/pull/10) (release verification, revocation stops tasks); PostgreSQL and widget tests in CI. Not deployed; admin domain and qualified reviewers are owner decisions.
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

## Implementation S0–S2 — mindfriend-front, 2026-12-01
Docs pinned at `6f2aef3`. Flutter 3.50.1 / Dart 3.14. Every PR ran `flutter analyze` and `flutter test` in front CI (`.github/workflows/ci.yml`). Evidence is host-only: no device, OEM or accessibility audit was run.

| Stage | PR | Merge | Scope | Tests |
|---|---|---|---|---|
| S0-01 + S1-01 | front #1 | a6525c3 | Pinned SHA, interim decisions (`docs/s0-baseline.md`), shell, RU/KK/EN l10n, 4-tab navigation, generic U15 | widget, ARB parity, text scale |
| S1-02 | front #2 | ba6c4cc | Guest workspace, encrypted SQLite (sqlite3mc), forward migrations with checksums, U01/U02/underage exit | L02, L04, L05, L06, L07, migration negatives |
| S2-01 | front #3 | d050908 | Versioned draft catalog 5×12, deterministic scheduler, program choice, baseline (U03/U04/U05) | ENG-01..06, BR-T01..06, DST gap/overlap |
| S2-02 | front #4 | 628b0d4 | Task events with idempotency and revisions, reschedule, pause/resume/stop, daily cap, reminder selection, calendar | IT/BR-T idempotency, stale revision, cap, quiet hours |
| S2-03 | front #5 | caeb892 | Completion, baseline comparison, check-ins, weekly review (54 mapping), proposals with base revision and expiry | ENG-07..12, WR-01..05, MET-06/07, OBS-03/04/06/10, BR-T07/T08/T18, PER-02/03/10/14, SIG-04 |
| S2-04 | front #6 | 12f0fef | Encrypted journal (U14), task artifacts, manual observations | ART-01..04, MET-01, lost-key lock, UX16 |

Not done in S0–S2, by plan: S3 hold UI and release flow, verified crisis resources, OS notification scheduling, privacy screen and export (ART-05); S4 cloud. Interim answers to open owner questions are recorded in front `docs/s0-baseline.md`: after card 12 → maintenance, no new cards; crisis numbers dev build only; KK/EN copy needs native review.
- [ ] Owner accepts proposed ADR-24–28 (40).
- [ ] Contract gaps C24–C28 (36) resolved in shared contracts.
- [ ] Contract gaps C29–C45 (36) found while building S3–S4 resolved in shared contracts (OpenAPI, reference DDL, 47, 53). Partial: C30–C32, C34, C36–C43, C45 aligned (docs #5); C29, C33, C35, C44 need decisions.
- [ ] Contract gaps C46–C63 (36) found while building S5 resolved in shared contracts (admin OpenAPI, reference DDL, 31, 37, 48). Partial: C46–C53, C57–C59, C61, C63 aligned (docs #5); C62 decided and built (admin #5); C54–C56, C60 need decisions.
- [ ] Contract gaps C64–C68 (36) found while connecting the app to the cloud resolved (enrollment creation and taskCreate in the cloud service, step-up, journal key scheme, client SQLite draft, ledger provisioning).

## Content keys, safety directory, ledger pruning — 2026-12-06
| Item | PR | Scope | Tests |
|---|---|---|---|
| INF07 key management (ADR-30) | admin #7 | keyring active/next/retired/revoked, detached signing (pending table, signature upload verified with the active key), reissue, offline `content-key` tool, "Выпуски" screen, runbook | api 260 (keys.test 19), web 21 |
| INF07 import | back #14 | `revokedKeyIds`; releases by a revoked key refused regardless of sequence; keyring form of `CONTENT_PUBLIC_KEYS` | 199 |
| INF07 app | front #21 | verifier reads `revokedKeyIds`; V10 `catalog_revoked_key`; revoked keys refused for good | 287 |
| C68 ledger pruning | back #15 | ledger migration 0002 checkpoint, pruner role, `ledger:prune`, restore gate refuses older backups | 201 |
| A10 safety directory (ADR-31) | admin #8, back #16, front #22 | doc 55 rows, clinical + per-locale review, independent publish into the signed release, ADM11 | api 296, web 24; back 211; front 295 |

Contracts: admin-openapi 0.7.0-draft (keys, pending release, signature, reissue, safety directory), admin DDL (`catalog_release_pending`, `safety_directory`, `safety_directory_review`).
- [x] Key rotation and revocation mechanism with tests (INF07); runbook written.
- [x] Owner decides where the production content key is stored: encrypted offline file kept by the owner (2026-12-06).
- [ ] First key ceremony; active and next public keys pinned in the app.
- [ ] Crisis contacts entered and verified in the A10 directory by the responsible person and clinical reviewer (doc 55); none entered yet.
- [ ] Owner accepts proposed ADR-30 and ADR-31 (40).
