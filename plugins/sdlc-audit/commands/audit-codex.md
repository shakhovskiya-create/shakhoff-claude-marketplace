---
description: "Request a second opinion from Codex CLI on a specific finding, file, decision, or area. Requires codex-plugin-cc to be installed."
argument-hint: "<what-to-check> [--context=<file-or-finding-id>]"
---

# /audit:codex - Codex Second Opinion

Вызвать Codex CLI как независимого ревьюера для **конкретной** проверки.

Это **отдельная** команда, не вызывается автоматически из `/audit:full`. Использовать когда:
- Нужно второе мнение на критический finding из аудита
- Нужно adversarial review архитектурного решения
- Подозреваешь что Claude что-то пропустил в конкретной области
- Перед merge сложного PR хочешь cross-model check

## Требования

- Установлен плагин `openai/codex-plugin-cc`
- Codex CLI работает (`codex --version` должно отвечать)
- Если Codex недоступен (геоблок РФ) - команда сообщит и предложит fallback через DeepSeek

## Аргументы

- `<what-to-check>` (обязательно): описание что проверять. Например:
  - "Review CRITICAL-003 from latest audit"
  - "Check the auth middleware in apps/auth/middleware.py for security issues"
  - "Review the migration plan in docs/migrations/v2.md"
- `--context=<path-or-id>` (опциональный): дополнительный контекст
  - Path к файлу: содержимое файла включается в промпт
  - Finding ID: содержимое finding'а из последнего аудита включается

## Шаги выполнения

### 1. Pre-flight

- Проверить что codex-plugin-cc установлен (наличие `/codex:review` или подобной команды)
- Если нет - инструкция: `/plugin marketplace add openai/codex-plugin-cc && /plugin install codex@openai-codex`

### 2. Build context

В зависимости от `<what-to-check>`:

- Если упоминается finding ID (`CRITICAL-003`): прочитать finding из `docs/audit/<latest>/BACKLOG.md`
- Если упоминается файл (`apps/auth/middleware.py`): прочитать файл
- Если общий вопрос ("review the auth flow"): собрать релевантные файлы (через grep по ключевым словам)

Собрать context в `/tmp/codex-context-<UUID>.md`.

### 3. Build prompt

Использовать template `templates/codex-review-prompt.template.md`. Структура:

```
You are an independent reviewer. The Claude-generated artifact below was 
audited by another agent. Your job is to find what was missed.

CONTEXT:
<context from step 2>

WHAT TO REVIEW:
<what-to-check from arguments>

REVIEW CRITERIA:
- What might break in production?
- What security implications exist?
- What edge cases were not considered?
- What assumptions are unverified?

OUTPUT FORMAT:
- For each finding: severity, evidence, impact, suggested fix
- End with: VERDICT: AGREE_WITH_CLAUDE / DISAGREE / FOUND_NEW_ISSUES
```

### 4. Invoke Codex

Через `/codex:review` (от codex-plugin-cc) с собранным контекстом, в read-only sandbox:

```
codex exec -m gpt-5.4-codex -s read-only -o /tmp/codex-result-<UUID>.md \
  "$(cat /tmp/codex-context-<UUID>.md)"
```

В реальности команда вызывает плагин codex-plugin-cc, не bash напрямую. Conventions плагина имеют приоритет.

### 5. Process result

- Прочитать output Codex
- Сравнить с original Claude finding (если есть)
- Если Codex нашёл новые issues которых не было в аудите - добавить их в BACKLOG.md как `[CODEX-NNN]` findings
- Если Codex не согласен с original finding - добавить заметку в BACKLOG.md под finding'ом

Создай `docs/audit/<latest>/codex-second-opinions/<TIMESTAMP>.md` с полным транскриптом.

### 6. Output to user

В чат:
- Краткая сводка: согласен Codex или нет
- Если new findings - перечислить с краткими описаниями
- Путь к полному транскрипту

## Fallback при недоступном Codex

Если codex-plugin-cc не установлен или Codex API недоступен:

1. Предложить установить плагин (если не установлен)
2. Если установлен но API недоступен (РФ блокировки):
   - Предложить fallback на **DeepSeek через OpenRouter** (модель `deepseek/deepseek-v4-pro`)
   - Через bash: использовать `aider --model openrouter/deepseek/deepseek-v4-pro --no-auto-commits --yes-always --message "<prompt>"`
   - Это менее ideal но даёт cross-family second opinion (Claude vs DeepSeek - разные тренировочные семьи)
3. Если ни Codex ни fallback не работают - сообщить пользователю и **не продолжать** (не делать review через ту же модель Claude)

## Принципы

1. **Codex всегда в read-only sandbox** - никаких side effects
2. **Не передавать секреты в context** - перед отправкой проверить файлы на хардкод секретов
3. **Не вызывать автоматически** - только по явной команде пользователя
4. **Сохранять полный транскрипт** для аудита аудита
