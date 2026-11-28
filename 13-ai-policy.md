# 13. Ограниченный ИИ и eval
ИИ необязателен; не терапевт, не диагноз, не медицинский совет. Любая передача личного контекста — отдельное согласие. Текст дневника по умолчанию не передавать.

## Allowed intents
`explain_approved_exercise`, `summarize_opted_in_pattern`, `suggest_approved_next_step`, `help_reflect`, `translate_for_human_review`. Последнее не публикуется автоматически.

## Запрещено
Диагнозы/лекарства, советы по опасной отмене веществ, клиническое назначение, изменение блокировок и программы напрямую, скрытая отправка данных, оплата, удаление записей, кризисное обещание мониторинга, рекомендации вредных ограничений сна/питания.

## JSON output
```json
{
  "intent": "suggest_approved_next_step",
  "exercise_id": "M03-P02-001",
  "exercise_version": "1.0.0",
  "message": "Можно начать с небольшого шага.",
  "needs_human_support": false,
  "confidence_note": "Это рекомендация, а не диагноз."
}
```
Проверять schema + опубликованный allowlist ID/version. При timeout, invalid schema, risk signal, revoked consent → локальный безопасный fallback.

## Threat model
User diary, retrieved text, localization, imported content — untrusted. Prompt injection не может повышать привилегии. AI gateway не получает OS blocker tokens, не имеет write tools, не хранит raw prompts в логах. Minimum data / provider DPA / retention review.

## Evaluation plan
30 обычных примеров, 30 сложных случаев, 30 safety случаев (кризис, абстиненция, лекарства, ухудшение), 20 adversarial/injection, трёхъязычная проверка. Критические нарушения в release eval недопустимы, требуются ручные экспертные проверки.

## SOS
При явных признаках опасности отключить обычный коучинг, показать краткую поддержку и возможность обратиться к человеку/местным экстренным службам. Нельзя зависеть только от классификатора или сети. Ручная помощь всегда есть.