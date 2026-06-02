---
description: Cross-model code review (4 models) against the AGENTS.md contract
argument-hint: "[task_ref or notes]"
---

Ты готовишь и запускаешь внешнее ревью текущих изменений силами панели из 4 моделей
(MCP-тул `review_panel`). Сами модели файлы НЕ читают и тесты НЕ гоняют - контекст и
evidence собираешь ТЫ и передаешь в тул. Это лечит и diff-only, и мусорный контекст.
Делай строго по шагам.

1. DIFF. Возьми изменения:
   - staged: `git diff --cached`
   - иначе диапазон ветки: `git diff $(git merge-base HEAD origin/main) HEAD`
   Сохрани полный текст.

2. CODE PATH (полный путь, не только diff). По измененным символам собери контекст через GitNexus:
   - `gitnexus_detect_changes()` - что реально затронуто
   - для ключевых символов `gitnexus_context({name})` и `gitnexus_impact({target, direction: "upstream"})`
   Сложи список путей: измененные файлы + их прямые callers/callees + затронутые тесты. Это `code_paths`.

3. EVIDENCE. Прогони проверки по AGENTS.md / Makefile и зафиксируй ФАКТ (не выдумывай):
   - тесты по затронутым частям, запиши passed/failed counts
   - полный 40-символьный commit SHA: `git rev-parse HEAD`
   - статус CI, если доступен
   Собери в один текст `evidence`. Чего нет - того нет.

4. ВЫЗОВ. Дерни `review_panel(diff=..., code_paths=[...], evidence="...", task_ref="<id задачи/AC/слаг>")`.
   task_ref попадет в verification-report (<repo>/.review/review-panel-report.json) для ai-scrum DoD.

5. ОТЧЕТ. Покажи агрегатный verdict и по каждой модели findings в формате AGENTS.md.
   Если verdict FAIL - НЕ коммить и не продолжай. Перечисли blocking/high и evidence gaps.
   Обойти можно только через WAIVE с owner и трекером, как в AGENTS.md.

$ARGUMENTS
