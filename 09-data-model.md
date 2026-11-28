# 09. ERD, сущности и версии
Модель проектная (до SQL/Prisma migration). UUID в едином формате, created/updated UTC; отдельно хранить IANA timezone и local_date. У персональных облачных записей `owner_id`; локальный guest идентификатор не является cloud account.

```mermaid
erDiagram
 USER ||--o{ CONSENT : grants
 USER ||--o{ GOAL : owns
 USER ||--o{ ENROLLMENT : starts
 PROGRAM_VERSION ||--o{ ENROLLMENT : defines
 PROGRAM_VERSION ||--o{ EXERCISE_VERSION : references
 ENROLLMENT ||--o{ TASK_OCCURRENCE : schedules
 TASK_OCCURRENCE ||--o{ TASK_EVENT : records
 ENROLLMENT ||--o{ ADAPTATION_PROPOSAL : proposes
 USER ||--o{ OBSERVATION : records
 USER ||--o{ CHECK_IN : submits
 USER ||--o{ JOURNAL_ENTRY : writes
 USER ||--o{ RESTRICTION_RULE : configures
 USER ||--o{ SYNC_CHANGE : syncs
```

| Сущность | Главные поля | Инвариант |
|---|---|---|
| ProgramVersion | program_id, semver, locale, status, hash, reviewer | Published content immutable, no self approval |
| Enrollment | owner_id, program_version, state, timezone, safety_hold | Resume by consent |
| TaskOccurrence | enrollment, template, local_date, timezone, original_occurrence, version | Не дублировать при переносе |
| TaskEvent | task_id, event_type, device_id, idempotency_key, occurred_at | Append-only, unique(owner_id, idempotency_key) |
| Observation | metric, value?, date, source, coverage_state | missing ≠ 0 |
| CheckIn | measure, score, date, source | Отдельно от OS metrics |
| JournalEntry | encrypted_text, key_ref, deleted_at, version | Local-first, cloud opt-in separately |
| AdaptationProposal | enrollment, evidence_window, rule_version, patch, rationale, status | Только пользователь принимает |
| RestrictionRule | device_id, apps, windows, enabled, consent_version | Only local, emergency cancel |
| Consent | owner_id, purpose, version, accepted_at, revoked_at | Раздельно для sync, AI, stats, blocking, diary sync |
| SyncChange | entity, revision, tombstone, operation_id, device_id | Anti-resurrection on delete |

## Sync priority
1. Delete tombstones и revoked consents имеют приоритет над старыми записями.
2. Task events append-only и deduplicated по operation_id.
3. Конфликт расписания требует решения пользователя, не silent last-write-wins.
4. Конфликт шифрованного дневника сохраняет доступные локальные варианты, не стирая один из них.
5. Сбой сети никогда не мешает локальному плану.

## Индексы и изоляция
`(owner_id, local_date)` для задач, `(owner_id, metric, date)` для observations, `(owner_id, updated_at)` для sync. Владение проверяется в API для каждого объекта, дополнительно рассмотреть PostgreSQL RLS. Админ не имеет доступа к тексту дневников.