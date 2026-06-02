# /// script
# requires-python = ">=3.10"
# dependencies = ["mcp>=1.2.0", "httpx>=0.27"]
# ///
"""MCP-сервер: тонкая обертка над panel_core.run_panel.

Запуск через uv (deps ставятся сами): uv run review_panel.py
Либо: pip install -r requirements.txt && python3 review_panel.py
"""

import sys
import pathlib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

from mcp.server.fastmcp import FastMCP

import panel_core

mcp = FastMCP("review-panel")


@mcp.tool()
async def review_panel(diff: str, code_paths: list[str] | None = None, evidence: str = "",
                       task_ref: str = "unspecified") -> dict:
    """Ревью diff панелью из 4 моделей по контракту AGENTS.md, один вызов.

    Модели сами файлы НЕ читают и тесты НЕ гоняют. Контекст и evidence собираешь
    ты (Claude Code) и передаешь сюда:
      diff       - вывод git diff по PR (полный текст).
      code_paths - пути к измененным файлам И их зависимостям (callers/callees, тесты).
                   Пусто -> diff-only -> панель валит в FAIL by design.
      evidence   - логи тестов с passed/failed, полный 40-символьный SHA, статус CI.
                   Пусто -> evidence gap -> FAIL by design.
      task_ref   - id задачи / AC / слаг фичи. Попадает в verification-report.

    Возвращает агрегатный verdict (PASS/FAIL), отчет каждой модели (review_md) и пишет
    verification-report в <repo>/.review/review-panel-report.json (схема маркетплейса,
    consumable ai-scrum DoD).
    """
    return await panel_core.run_panel(
        diff=diff, code_paths=code_paths or [], evidence=evidence, task_ref=task_ref
    )


if __name__ == "__main__":
    mcp.run()
