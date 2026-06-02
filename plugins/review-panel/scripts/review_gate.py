#!/usr/bin/env python3
"""Жесткий гейт ревью на базе той же panel_core. Опционален.

Ставится как git-хук (рекомендую pre-push: реже и дешевле pre-commit).
Сам берет diff и измененные файлы из git, evidence из <repo>/.review/evidence.txt.
На общий FAIL печатает отчеты в stderr и выходит ненулевым кодом -> git рубит push.
Также пишет verification-report в <repo>/.review/review-panel-report.json.

Установка см. README -> "Жесткий гейт". Запускать через uv, чтобы был httpx.

ВНИМАНИЕ: один прогон = 4 frontier-модели, gpt-5.5 самый дорогой.
Не вешай на pre-commit при частых коммитах.
"""

import sys
import pathlib
import subprocess
import asyncio

# scripts/ и server/ - соседи под корнем плагина. resolve() проходит симлинк.
HERE = pathlib.Path(__file__).resolve().parent
SERVER = HERE.parent / "server"
if not (SERVER / "panel_core.py").exists():
    print(f"ERROR: panel_core.py not found at {SERVER}", file=sys.stderr)
    sys.exit(1)
sys.path.insert(0, str(SERVER))

import panel_core

FAIL_EXIT = 1  # git: любой не-ноль рубит push. Для хука Claude Code (PreToolUse/Stop) поставь 2.
ZERO = "0" * 40


def sh(args: list[str]) -> str:
    return subprocess.run(args, capture_output=True, text=True).stdout


def _push_range(g: list[str]) -> tuple[str, str, list[str]]:
    """pre-push передает по stdin строки '<local_ref> <local_sha> <remote_ref> <remote_sha>'.
    Возвращаем (mode, diff, code_paths):
      'range'  - есть пушируемый диапазон (remote_sha..local_sha, весь набор коммитов);
      'manual' - нет stdin (ручной запуск) -> нужен fallback на staged/HEAD;
      'skip'   - удаление ветки или пустой диапазон -> выходим 0, ревьюить нечего."""
    if sys.stdin.isatty():
        return "manual", "", []
    line = sys.stdin.readline().strip()
    if not line:
        return "manual", "", []
    parts = line.split()
    if len(parts) < 4:
        return "manual", "", []
    local_sha, remote_sha = parts[1], parts[3]
    if local_sha == ZERO:  # удаление ветки - ревьюить нечего
        return "skip", "", []
    if remote_sha == ZERO:  # новая ветка: merge-base с origin/main, иначе вся ветка
        base = sh(g + ["merge-base", local_sha, "origin/main"]).strip()
        if not base:
            # пустое дерево репозитория -> diff всей ветки (поддерживает sha1/sha256)
            base = sh(g + ["hash-object", "-t", "tree", "/dev/null"]).strip()
    else:
        base = remote_sha
    diff = sh(g + ["diff", base, local_sha])
    if not diff.strip():
        return "skip", "", []
    names = sh(g + ["diff", base, local_sha, "--name-only"]).split()
    return "range", diff, names


def main() -> int:
    root = panel_core._root()
    g = ["git", "-C", str(root)]

    mode, diff, code_paths = _push_range(g)
    if mode == "skip":  # удаление ветки / пустой диапазон - пропускаем push
        return 0
    if mode == "manual":  # ручной запуск вне pre-push: staged, иначе последний коммит
        diff = sh(g + ["diff", "--cached"])
        name_args = ["diff", "--cached", "--name-only"]
        if not diff.strip():
            diff = sh(g + ["diff", "HEAD~1", "HEAD"])
            name_args = ["diff", "HEAD~1", "HEAD", "--name-only"]
        if not diff.strip():
            return 0
        code_paths = sh(g + name_args).split()

    branch = sh(g + ["rev-parse", "--abbrev-ref", "HEAD"]).strip() or "unspecified"

    ev_file = root / ".review" / "evidence.txt"
    evidence = ev_file.read_text(encoding="utf-8") if ev_file.exists() else ""

    result = asyncio.run(panel_core.run_panel(
        diff=diff, code_paths=code_paths, evidence=evidence, root=root, task_ref=branch
    ))

    if result["verdict"] != "PASS":
        print("=== CROSS-MODEL REVIEW: FAIL ===", file=sys.stderr)
        print("Policy:", result["policy"], file=sys.stderr)
        print("Not passed:", ", ".join(result["not_passed"]), file=sys.stderr)
        print("Report:", result.get("report_path"), file=sys.stderr)
        for r in result["reviews"]:
            if r["verdict"] != "PASS":
                print(f"\n--- {r['model']} [{r['verdict']}] ---", file=sys.stderr)
                print(r["review_md"], file=sys.stderr)
        return FAIL_EXIT

    print("Cross-model review PASS:", ", ".join(result["passed"]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
