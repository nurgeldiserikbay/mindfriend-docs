# 17. Контент, ревью и локализация
## Lifecycle
`draft → editorial_review → clinical_review → legal_license_review → approved → published → retired`. Автор не утверждает собственную версию. Опубликованная версия immutable, изменения только через новую версию. При safety incident отозвать проблемную версию и предложить fallback; ограничение доставки update offline учитывать отдельно.

## Exercise definition
ID, version, title, population, age, method, purpose, precise steps, length, stop conditions, risks/exclusions, source ID, license/translation rights, review identities, approved_at, expires_at, locales ru/kk/en, incident history.

## Seed tasks (неклинические демо-примеры)
| ID | Направление | Задача | Метод |
|---|---|---|---|
| TASK-P01-001 | Скроллинг | Замечать обстоятельства открытия соцсети | Self-monitoring |
| TASK-P01-002 | Скроллинг | Выключить одно необязательное уведомление | Stimulus control |
| TASK-P02-001 | Прокрастинация | Выбрать первый посильный шаг | Chunking |
| TASK-P02-002 | Прокрастинация | Составить «если–то» план | Implementation intentions |
| TASK-P03-001 | Концентрация | Выбрать короткое добровольное окно фокуса | Stimulus control |
| TASK-P04-001 | Режим | Запланировать комфортное опорное событие | Routine |
| TASK-P05-001 | Стресс | Назвать одну доступную поддержку | Problem solving |

Автоматический перевод клинических шкал запрещён. Для ru/kk/en нужно ручное утверждение носителем языка и экспертом, а также проверка лицензии.