# 08. Доказательность, источники и лицензии
**Статус: исследовательский реестр на 28.11.2026.** Доказанность отдельной методики не означает доказанность приложения MindFriend. Каждое медицинское утверждение требует отдельного clinical sign-off.

| ID | Первичный источник | Для чего | Ограничение |
|---|---|---|---|
| E01 | [WHO, Psychological self-help interventions (2026)](https://www.who.int/publications/i/item/9789240120785) | Принципы структурированной самопомощи | Нельзя переносить эффект отдельных вмешательств на приложение |
| E02 | [WHO, Doing What Matters in Times of Stress](https://www.who.int/publications/i/item/9789240003927) | Упражнения по стрессу | Проверка коммерческой лицензии/перевода |
| E03 | [NICE NG222](https://www.nice.org.uk/guidance/ng222/chapter/recommendations) | Guided self-help, CBT и BA | Клиническая рекомендация, не автоматическое назначение |
| E04 | [NICE digitally enabled therapies](https://www.nice.org.uk/guidance/htg676/chapter/2-The-technology) | Граница терапии с сопровождением | Не является сертификацией MindFriend |
| E05 | [WHO Step-by-Step](https://www.who.int/publications/i/item/B09738) | Образец структурированного digital intervention | Требуются разрешения/клиническая экспертиза |
| E06 | [Google Play Accessibility policy](https://support.google.com/googleplay/android-developer/answer/10964491) | Android store compliance | Повторная проверка перед релизом |
| E07 | [Android UsageStatsManager](https://developer.android.com/reference/android/app/usage/UsageStatsManager) | Сбор usage statistics | Не реализует блокировку |
| E08 | [Apple Family Controls entitlement](https://developer.apple.com/documentation/FamilyControls/requesting-the-family-controls-entitlement) | iOS permissions | Нужна entitlement для распространения |

## Evidence / claims registry
Для каждого заявления в приложении хранить `claim_id`, точный текст на ru/kk/en, problem scope, ссылку на источник, population/comparator/outcome, limitations, license, responsible clinician, review date и expiry. Для каждого упражнения: source ID, method ID, risks, stop conditions и approval.

Уровень уверенности в конкретной реализации: **гипотеза до независимого исследования/пилота**. Запрещены формулировки «лечит зависимость», «избавляет от дофаминовой интоксикации», «эффект гарантирован за 30 дней», «клинически доказано для MindFriend» без собственного надлежащего подтверждения.

## Лицензии
Книги, опросники, иллюстрации, аудио, переводы и клинические протоколы проверяются отдельно. Публикация ссылки ≠ право копировать материал. Не использовать тексты WHO или иные защищенные материалы дословно без прав. Не изменять валидированные шкалы и не выдумывать интерпретации.

## Источниковая карточка
`id, title, authors, year, url_or_doi, population, intervention, comparator, outcome, limitations, copyright, translation_rights, last_verified_at, reviewed_by, status`.