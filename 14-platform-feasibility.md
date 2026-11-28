# 14. Feasibility: Android/iOS
**Usage statistics ≠ право блокировать сторонние приложения.**

## Android
- `UsageStatsManager` и `PACKAGE_USAGE_STATS` требуют специального пользовательского разрешения; проверить реальную точность с Android/OEM.
- Manual input и soft reminders — default fallback.
- Любой доступ через AccessibilityService сначала проходит Google Play policy review, disclosure и user consent; нельзя обходить систему или скрыто управлять сторонними приложениями.
- Интерфейс `BlockerAdapter`: `capabilities()`, `enableWithConsent()`, `disableAll()`. Реализация зависит от подтверждённой policy compliance.
- Проверить reboot, permission revoke, process death, OEM battery optimization, offline emergency bypass, strict mode expiry.

## iOS
- FamilyControls, ManagedSettings, DeviceActivity с entitlement + пользовательской авторизацией; распространение требует разрешения Apple. При отсутствии entitlement — мягкие рекомендации и local notifications.
- Нельзя обещать блокировку Shorts/Reels отдельно.

| Feature | Android | iOS |
|---|---|---|
| Ручной дневник | Да | Да |
| Локальные напоминания | С разрешением | С разрешением |
| Usage data | Usage Access / API constraints | Entitlement / Screen Time constraints |
| Блокировка чужих приложений | Не гарантирована | При entitlement и допуске |
| Отмена наших правил | Обязательная офлайн | Обязательная офлайн |

## OS spike gate
Device matrix, Android/iOS versions, OEM, permission screens, capability JSON, app store policy assessment, offline/kill/reboot evidence. Без этого не заявлять готовность strict mode.

Sources: [Android UsageStatsManager](https://developer.android.com/reference/android/app/usage/UsageStatsManager), [Google Play policy](https://support.google.com/googleplay/android-developer/answer/10964491), [Apple entitlement](https://developer.apple.com/documentation/FamilyControls/requesting-the-family-controls-entitlement).