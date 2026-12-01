# AGENTS.md — инструкции Claude и другим coding agents
1. Прочитать README и документы 01–55 и contracts/, в особенности Product, Engine, Safety, Data model и Acceptance tests.
2. Документы — DRAFT: не трактовать психологические гипотезы как утверждённые клинические протоколы. Не публиковать health claims без независимой экспертизы.
3. Разработка вертикальными срезами: local shell → tasks → progress → limits feasibility → optional cloud; каждый срез включает тесты, доступность и ошибки.
4. Главный сценарий работает офлайн, без аккаунта и ИИ. ИИ никогда не является authority для safety и не меняет ограничения.
5. Не собирать чувствительные данные без необходимости. Не писать тексты дневников в логи. Не обходить Android/iOS политики.
6. Не ослаблять тесты ради зеленого CI. Перед PR сверить main, после изменения запустить реальные проверки и указать их результаты.
7. После каждого этапа обновлять [07-checklist.md](07-checklist.md), прикладывая evidence и блокеры. Процент готовности по принятым взвешенным критериям, не по количеству коммитов.
8. Любое спорное решение оформлять ADR. Отзыв прав пользователя, удаление данных и отмена ограничений имеют приоритет над синхронизацией.
9. Clinical/legal/platform gate не закрывать без внешнего подтверждения.
10. Первая задача: Gate 0 spike/решения, затем Foundation + Daily loop. Предлагать понятные, небольшие PR без конфликтов, не параллелить правки тех же файлов.

## Порядок реализации и критерии остановки
- S0: зафиксировать commit документации, проверить 19,36,39,40,07; запустить CI contracts; противоречия оформить ADR, не выбирать молча.
- S1: Flutter shell, guest workspace, SQLite migrations, synthetic fixtures; offline onboarding U01–U04. Exit: migration, isolation, accessibility tests.
- S2: immutable catalog, scheduler, task events, progress, review and personalization (20–23,38,44). Exit: ENG/IT/PER scenarios with evidence.
- S3: privacy, hold, offline support, reminder-only restrictions (25,28,45). Exit: HOLD/R/L scenarios; no unreviewed crisis copy in public builds.
- S4: optional cloud auth, sync, export/deletion (26,27,38,46,47,50,51,53); verify SQL grants and transaction boundaries before enabling endpoints. Exit: AUTH/SYNC/PRIV/PF/RET/DR tests.
- S5: admin content lifecycle (29,31,37,48), signed content and independent approvals; optional billing/AI only after core acceptance.
- S6: device/policy, clinical/legal/locale review and pilot before public release. Enforced restrictions remain disabled until approved.
Each slice: read normative documents, list unresolved decisions, implement minimal vertical slice, run tests, report exact commands/results/commit and update 07. Never treat proposed defaults or draft exercise content as approved. If contracts disagree, stop affected slice and document resolution; unrelated safe work may continue. No production credentials or real personal data in fixtures.

S4 must not enable cloud traffic until scoped function bodies, retention workers, artifact cleanup and independent recovery ledger are implemented and tested. Draft SQL fixtures do not substitute for concurrent transaction or recovery drills.

## Старт реализации
Использовать 16 задач из 12-delivery-plan.md как основной backlog и 07-checklist.md как журнал evidence. Начать с S0-01: зафиксировать SHA документации, проверить CI, перечислить неутверждённые ADR и определить безопасный локальный срез. Затем S1-01/S1-02 на синтетических данных. Не включать облако, платежи, AI или принудительные ограничения до соответствующих gate. В отчёте каждой задачи указать ID, изменённые файлы, команды и результаты тестов, commit, блокеры и следующий допустимый шаг. Не считать наличие документации доказательством реализации или внешнего одобрения.
