# 15. User flows, error states, accessibility
## Flow A — onboarding
`Welcome → age 18+ → one goal → busy/quiet hours → optional permissions → explicit consent → program explanation → first task`. Все необязательные шаги можно пропустить; запись возраста минимизирована.

## Flow B — task
`Today → Start → Done / Skip / Reschedule / Cancel → local TaskEvent → progress`. Не штрафовать, не обнулять серии. Repeat click идемпотентен.

## Flow C — adaptation
`Weekly review → explanation + measurement coverage → suggested action → accept/reject → new plan version`. Отказ оставляет прежний план; safety hold означает только смягчение, паузу, поддержку.

## Flow D — limits
`Explanation → capability check → select apps → emergency exemptions → time windows → preview → permission → active indicator`. `Disable now` работает без сети, подписки и ИИ. Отказ в разрешении → soft mode.

## Flow E — SOS
`Persistent Help → offline verified local resources → human/emergency option → optional return`. Не говорить, что круглосуточно отслеживаем риск.

## Required states
Loading, empty, offline, partial permission, denied, no-data, conflict, paused, safety hold, content retired, large text, reduced motion. Не подменять missing data нулём.

## Accessibility
WCAG 2.2 AA как ориентир для дизайна, dynamic font, screen reader, sufficient contrast, touch targets, semantic labels, non-color indicators. RU/KK/EN texts проверяют носители языка с клинической проверкой смысла.