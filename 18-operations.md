# 18. Production, telemetry, incident handling
Dev/staging only synthetic data. Production secrets в secret manager. Никакие raw journal/check-in/prompt и персональные сведения не попадают в crash/analytics. Backup restoration drills и документированные RTO/RPO до выпуска облака.

## Safety invariants
- SOS и `disableAll()` работают локально и офлайн.
- Cloud outage не блокирует local daily loop.
- Security incident → ключи/сессии отозваны, обработка по закону, AI data export paused.
- Content incident → retire(version), safe fallback, сигнал об отзыве.
- Никакой скрытой аналитики и рекламных SDK.

## Allowed telemetry
Startup duration, coarse error categories, opted-in aggregate completion and sync retries. Нельзя логировать тексты дневника/мыслей, ответы опросников, списки посещённых сайтов, чужие скриншоты или raw prompts.

## Incident levels
SEV1: физический риск, раскрытие дневников, блокировка emergency functionality; немедленная остановка опасной функции и расследование. SEV2: нарушение content policy, sync loss, неправильная аналитика. SEV3: некритичный UX. Ответственные, сроки и контакты утверждаются до пилота.

## Release
Feature flags, staged rollout, rollback, support process, incident postmortem without sensitive user data. Owner запрещает публичный запуск без Gate 4.