# MindFriend — проектная документация

Рабочее название. Продукт: добровольная и безопасная система самопомощи для цифровых привычек, прокрастинации, концентрации, стресса и режима дня. Приложение не диагностирует и не лечит психические расстройства. Пользователь всегда может остановить программу и снять ограничения.

## Документы

| Файл | Раздел |
|---|---|
| [01-product.md](01-product.md) | Продукт и требования |
| [02-methods.md](02-methods.md) | Методики, программы |
| [03-engine.md](03-engine.md) | Движок задач и адаптации |
| [04-ux.md](04-ux.md) | UX и ограничения |
| [05-architecture.md](05-architecture.md) | Архитектура |
| [06-safety.md](06-safety.md) | Безопасность |
| [07-checklist.md](07-checklist.md) | Master checklist |
| [08-evidence.md](08-evidence.md) | Источники и лицензии |
| [09-data-model.md](09-data-model.md) | ERD и модели данных |
| [10-api-contract.md](10-api-contract.md) | API |
| [11-acceptance-tests.md](11-acceptance-tests.md) | Приемка и тесты |
| [12-delivery-plan.md](12-delivery-plan.md) | Roadmap, ADR, риски |
| [13-ai-policy.md](13-ai-policy.md) | AI safety |
| [14-platform-feasibility.md](14-platform-feasibility.md) | Android/iOS |
| [15-ux-flows.md](15-ux-flows.md) | User flows |
| [16-privacy-compliance.md](16-privacy-compliance.md) | Privacy |
| [17-content-workflow.md](17-content-workflow.md) | Контент и переводы |
| [18-operations.md](18-operations.md) | Эксплуатация |
| [AGENTS.md](AGENTS.md) | Правила для Claude/ИИ |

**Статус:** спецификации v0.2 draft, не клинически проверенный продукт. Перед запуском обязательны психологическая, юридическая и платформенная проверки. Русский, казахский, английский — целевые языки. Android-first, локальный режим без регистрации/ИИ/сети.
## Specification completion and validation
- [19. documentation-gates](19-documentation-gates.md)
- [20. product-rules](20-product-rules.md)
- [21. program-catalog](21-program-catalog.md)
- [22. exercise-cards](22-exercise-cards.md)
- [23. engine-formal-spec](23-engine-formal-spec.md)
- [24. content-evidence-review](24-content-evidence-review.md)
- [25. restriction-engine](25-restriction-engine.md)
- [26. storage-contract](26-storage-contract.md)
- [27. auth-session-contract](27-auth-session-contract.md)
- [28. local-storage](28-local-storage.md)
- [29. admin-panel](29-admin-panel.md)
- [30. mobile-screen-spec](30-mobile-screen-spec.md)
- [31. admin-permissions](31-admin-permissions.md)
- [32. monetization](32-monetization.md)
- [33. threat-model](33-threat-model.md)
- [34. infrastructure](34-infrastructure.md)
- [35. nonfunctional-requirements](35-nonfunctional-requirements.md)
- [36. contract-audit](36-contract-audit.md)
- [37. admin-auth-security](37-admin-auth-security.md)
- [38. import-task-transactions](38-import-task-transactions.md)
- [39. traceability](39-traceability.md)
- [40. architecture-decisions](40-architecture-decisions.md)
- [Contract validation workflow](.github/workflows/docs-contracts.yml)
- [User OpenAPI](contracts/openapi.json)
- [Admin OpenAPI](contracts/admin-openapi.json)
- [PostgreSQL](contracts/postgres-draft.sql)
- [Admin PostgreSQL](contracts/admin-postgres-draft.sql)
- [SQLite](contracts/sqlite-draft.sql)

All contracts remain drafts until validation and gate acceptance. No clinical or production readiness claimed.

- [41. Evidence register](41-evidence-register.md)
- [42. Card review protocol](42-card-review-protocol.md)
- [43. Card evidence matrix](43-card-evidence-matrix.md)
- [44. Personalization contract](44-personalization-contract.md)

- [45. Safety hold](45-safety-hold-contract.md)
- [46. Sync reconciliation](46-sync-reconciliation.md)
- [47. Privileged access](47-privileged-access-contract.md)
- [48. Admin factor lifecycle](48-admin-factor-lifecycle.md)

- [49. Final audit](49-final-audit.md)
- [50. Retention contract](50-retention-contract.md)
- [PostgreSQL grants](contracts/postgres-grants-draft.sql) and [negative privilege fixtures](contracts/postgres-grants-invariants.sql)

- [51. Privileged functions specification](51-privileged-functions-spec.md)

- [52. MVP metric registry](52-metric-registry.md)

- [53. Recovery verification](53-recovery-verification.md)
- [54. Safety signal, hold authority, weekly review inputs](54-safety-signal-and-hold.md)
- [55. Offline crisis resources](55-crisis-resources.md)
