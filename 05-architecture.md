# 05. Архитектура
Стек: Flutter + Kotlin/Swift adapters; SQLite с защищённым хранением ключей; NestJS + PostgreSQL для опциональной синхронизации; React для редактора контента. Redis только после подтвержденной потребности. Cloud необязателен для ежедневной программы.

```mermaid
flowchart TD
 UI[Flutter mobile UI] --> Engine[Deterministic local program engine]
 Engine --> SQLite[(Encrypted local storage)]
 Engine --> OS[Optional OS permission adapters]
 Engine --> Sync[Opt-in synchronization]
 Sync --> API[NestJS API]
 API --> PG[(PostgreSQL)]
 Admin[Content admin] --> API
 API --> AI[Restricted optional AI gateway]
```

## Модели
User, Consent, Goal, ProgramTemplate, ProgramVersion, ExerciseVersion, Enrollment, TaskOccurrence, TaskEvent, ScheduleRule, RestrictionRule, Observation, CheckIn, JournalEntry, Review, AdaptationProposal, ContentApproval, AuditEvent и SyncChange. У всех облачных личных сущностей owner_id. Утверждённый контент immutable.

## Системные требования
- Локальный plan, tasks, diary, progress, SOS без сети, аккаунта и ИИ.
- API owner checks + UUID access control; idempotent events; optimistic locking; 409 conflict.
- Отмена согласия, удаление и выключение блокировок имеют приоритет над offline data.
- Никаких дневников и секретов в логах.
- ИИ получает только ограниченный контекст после opt-in и возвращает структурированную рекомендацию из утверждённого allowlist.
- Время UTC для фактов + отдельные `local_date`/`timezone` для расписания.

Детали: [09-data-model.md](09-data-model.md), [10-api-contract.md](10-api-contract.md), [13-ai-policy.md](13-ai-policy.md).