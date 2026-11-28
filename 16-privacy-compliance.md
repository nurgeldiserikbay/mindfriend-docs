# 16. Privacy, consent, legal checklist
**Не юридическое заключение.**

| Категория | Пример | Default |
|---|---|---|
| Локальный план | goal, tasks, check-ins | Local |
| Дневник | свободный текст | Local encrypted |
| Usage analytics | минуты приложений | Local by default |
| Аккаунт | credentials | Отсутствует у гостя |
| Sync | metadata/changes | Отдельный opt-in |
| AI input | selected approved context | Отдельный opt-in |
| Logs | request ID, status, latency | No sensitive payloads |

Согласия отдельно для sync, diary sync, usage access, restrictions, AI, analytics. Revocation до следующей передачи. Export читаемый и защищённый; delete создаёт tombstone, old device не восстанавливает записи. Backup expiry должен иметь документированный срок.

Юрист проверяет Казахстан (включая требования к хранению и локализации данных), применимость GDPR, transfer of data, несовершеннолетних, health product classification, Google Play и Apple rules. Не утверждать, что уже соответствует требованиям.

DPIA до облачного пилота: data-flow, minimization, legal basis, vendors/processors, retention, breach response, transfer assessment, privacy-by-design. Отсутствуют рекламные SDK и продажа психологических данных; SOS/отмена ограничений/удаление не за paywall.