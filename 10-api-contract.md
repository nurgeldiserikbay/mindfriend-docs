# 10. API v1 — draft contract
**Устарело как источник формата:** wire-format authority — [contracts/openapi.json](contracts/openapi.json) (см. 27). Эта таблица оставлена как краткий обзор; при расхождении действует OpenAPI. Local guest mode не требует сервера. Base path `/v1`, ISO 8601 timestamps (UTC для фактов, IANA timezone для локальных правил).

## Общие правила
Успех: `{ "data": ..., "meta": ... }`. Ошибка: `{ "error": { "code": "...", "message": "...", "details": [] }, "request_id": "..." }`. HTTP 400 malformed, 401 unauthenticated, 403 forbidden, 404 отсутствует/чужой объект (не раскрывать наличие), 409 conflict/stale, 422 domain error, 429 rate limit, 503 unavailable.

`Idempotency-Key` обязателен для событий и retry-safe writes, конфликт разных payload под одним ключом — 409. Серверный owner check для каждого private ресурса; optimistic concurrency по `version`.

| Метод | Endpoint | Body/результат | Auth |
|---|---|---|---|
| GET | /programs?locale=ru | опубликованные ProgramSummary[] | Public |
| GET | /programs/{id}/versions/{version} | Immutable ProgramVersion | Public |
| POST | /enrollments | programVersionId, timezone, goalId? → 201 | User |
| PATCH | /enrollments/{id} | action pause/resume/stop/maintenance; expectedVersion | Owner |
| GET | /tasks?from=&to= | TaskOccurrence[] | Owner |
| POST | /tasks/{id}/events | type done/skipped/rescheduled; expectedVersion | Owner |
| POST | /observations | metric, date, value?, source, coverageState | Owner |
| POST | /check-ins | date, measure, value | Owner |
| GET | /reviews?from=&to= | Review with coverage | Owner |
| GET | /proposals | AdaptationProposal[] | Owner |
| POST | /proposals/{id}/decision | decision accept/reject; expectedVersion | Owner |
| POST | /consents | purpose, version, decision grant/revoke | Owner |
| POST | /sync | cursor, changes → nextCursor/conflicts | Owner |
| POST | /me/export | job id for encrypted export | Owner |
| DELETE | /me | reauthentication, tombstone receipt | Owner |
| POST | /ai/suggest | intent, approvedContext, consentVersion | Owner + AI opt-in |

## Event sample
```json
{
  "taskId": "bd447550-bfc8-47f2-a4fa-96ec030644bb",
  "type": "done",
  "occurredAt": "2026-11-28T09:30:00+05:00",
  "expectedVersion": 3
}
```
Response:
```json
{"data":{"taskId":"bd447550-bfc8-47f2-a4fa-96ec030644bb","status":"done","version":4},"meta":{"deduplicated":false}}
```

## Security and paging
Cursor pagination, default 25 max 100. Admin API отдельно, RBAC и MFA. Rate limits, no sensitive error payloads. Export/delete + delayed resync require integration tests. AI gateway cannot write task state, restrictions or send third-party messages.

## Status
Машиночитаемый контракт OpenAPI 3.1 существует в `contracts/openapi.json` и проверяется CI (`scripts/validate_contracts.py`). Перечень событий задач и полей см. там (включая `cancelled`, `in_progress`, `corrected`); контрактные тесты приложения остаются задачей реализации.