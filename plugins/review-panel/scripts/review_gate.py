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


def sh(args: list[str]) -> str:
    return subprocess.run(args, capture_output=True, text=True).stdout


def _is_zero(sha: str) -> bool:
    """All-zero OID (удаление/новый реф). Длина зависит от хеша репо
    (40 для SHA-1, 64 для SHA-256), поэтому проверяем состав, не длину."""
    return bool(sha) and set(sha) == {"0"}


def _names(g: list[str], base: str, local_sha: str) -> list[str]:
    # splitlines, не split: имена файлов могут содержать пробелы/табы.
    return [n for n in sh(g + ["diff", base, local_sha, "--name-only"]).splitlines() if n]


def _ref_range(g: list[str], local_sha: str, remote_sha: str) -> tuple[str, list[str]]:
    """diff одного пушируемого рефа. ('', []) если ревьюить нечего."""
    if _is_zero(local_sha):  # удаление ветки/тега
        return "", []
    if _is_zero(remote_sha):  # новый реф: merge-base с origin/main, иначе вся ветка
        base = sh(g + ["merge-base", local_sha, "origin/main"]).strip()
        if not base:
            # пустое дерево репозитория -> diff всей ветки (поддерживает sha1/sha256)
            base = sh(g + ["hash-object", "-t", "tree", "/dev/null"]).strip()
    else:
        base = remote_sha
    diff = sh(g + ["diff", base, local_sha])
    if not diff.strip():
        return "", []
    return diff, _names(g, base, local_sha)


def _push_range(g: list[str]) -> tuple[str, str, list[str]]:
    """pre-push шлет по stdin ПО СТРОКЕ НА КАЖДЫЙ пушируемый реф:
    '<local_ref> <local_sha> <remote_ref> <remote_sha>'. Ревьюим ВСЕ рефы
    (иначе мульти-пуш обходит гейт), склеивая их диффы. Возвращаем (mode, diff, code_paths):
      'range'  - есть что ревьюить (объединение диапазонов всех рефов);
      'manual' - нет stdin (ручной запуск) -> fallback на staged/HEAD;
      'skip'   - все рефы пусты/удаления -> выходим 0."""
    if sys.stdin.isatty():
        return "manual", "", []
    lines = [ln.strip() for ln in sys.stdin.read().splitlines() if ln.strip()]
    if not lines:
        return "manual", "", []
    diffs: list[str] = []
    paths: list[str] = []
    for line in lines:
        parts = line.split()
        if len(parts) < 4:
            continue
        d, names = _ref_range(g, parts[1], parts[3])
        if d:
            diffs.append(d)
            paths.extend(names)
    if not diffs:
        return "skip", "", []
    seen: set[str] = set()
    uniq = [p for p in paths if not (p in seen or seen.add(p))]
    return "range", "\n".join(diffs), uniq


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
