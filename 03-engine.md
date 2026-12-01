# 03. Движок задач, расписания, адаптации
## Состояния
Enrollment: `draft → baseline → active → maintenance → completed`; из baseline/active/maintenance доступны `paused` и `stopped`. Возобновление — только с подтверждением. Safety hold ортогонален lifecycle: при активации нетерминальная программа переводится в `paused`, усиление запрещено; локальный источник истины — `safety_control` (45, 54).
Task: `planned → in_progress → done/skipped/cancelled`. Просрочка вычисляется; перенос связан с исходной occurrence, не создаёт двойной нагрузки.

## Планировщик
Вход: календарь, IANA timezone, занятость, сон, quiet hours, preferred windows, program version и предел нагрузки. По умолчанию одна новая необязательная карточка в день, явные повторы до лимита 3 (норматив — 23, 44); продуктовая гипотеза. Не ставить во время сна. При конфликте предлагать другое окно. DST: хранить локальное намерение + timezone и разрешать ambiguous local times; notification idempotency по task_id + occurrence.

## Weekly adaptation
```text
if safety_signal: return safety_support_and_hold
if paused_or_stopped: return no_new_tasks
if insufficient_data: return keep_plan_and_optional_checkin
if burden_high_or_wellbeing_worse: return propose_reduce_or_pause
if goal_met_and_user_ready: return propose_maintenance_or_next_step
return propose_keep_or_adjust
```
Каждое предложение имеет explanation, source coverage и версию правила; пользователь принимает или отклоняет. ИИ ничего не меняет напрямую. Отсутствие ответа оставляет исходный план. Пороги определяются как продуктовые гипотезы, не медицинские нормы.

## Расчёт прогресса
Completion rate = done / (done + skipped + expired) для завершившихся окон; cancelled исключены; перенесённая occurrence учитывается один раз. При знаменателе 0 — `no_data`. Screen time = среднее по наблюдаемым дням; отдельно coverage = observed_days / eligible_days. При низкой coverage сравнительный процент недоступен. Self-report отдельно от автоматических данных; никакой причинности из корреляции. Отмена разрешения или отключение приложений не равны улучшению.

## Контроль выполнения
Доступны done, skip, cancel, reschedule. Каждое действие порождает append-only TaskEvent, дедуп по operation_id. Запрещены наказания, обнуление серии и стигматизирующие сообщения. Пропуски → предложение облегчить план, не усилить.

## Ограничения
Rules создаются только локально после согласия, на выбранные приложения и интервалы. `disableAll()` должен работать офлайн и без подписки. При отзыве прав или ошибке — fail-open, без скрытого восстановления. Обязательно исключать экстренные функции.