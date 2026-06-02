"""Ядро ревью-панели. Чистая логика, без MCP и без Claude Code.

run_panel -> опрос N моделей через OpenRouter параллельно -> агрегат + verification-report.
И MCP-сервер (review_panel.py), и git-хук (scripts/review_gate.py) импортируют это ядро.

Корень репозитория (где лежат AGENTS.md и доки) определяется через git, поэтому
плагину не нужны абсолютные пути. Отчет пишется в формате schemas/verification-report.schema.json
маркетплейса, чтобы ai-scrum/solo-sdlc могли взять вердикт панели в DoD.
"""

import os
import json
import asyncio
import pathlib
import tempfile
import subprocess
from datetime import datetime, timezone
from typing import Any

import httpx

OPENROUTER_URL = "https://openrouter.ai/api/v1/chat/completions"
REFERER = "https://github.com/shakhovskiya-create/shakhoff-claude-marketplace"

def _root() -> pathlib.Path:
    env = os.environ.get("PROJECT_ROOT")
    if env:
        return pathlib.Path(env).resolve()
    try:
        top = subprocess.run(
            ["git", "rev-parse", "--show-toplevel"],
            capture_output=True, text=True, check=True,
        ).stdout.strip()
        if top:
            return pathlib.Path(top).resolve()
    except Exception:
        pass
    return pathlib.Path(".").resolve()


# Только эти ключи берем из .env. НЕ грузим произвольные переменные (иначе
# репо-контролируемый .env мог бы подсунуть HTTPS_PROXY/SSL_CERT_FILE и т.п.
# и повлиять на наш httpx-запрос к OpenRouter).
_DOTENV_KEYS = ("OPENROUTER_API_KEY", "REVIEW_POLICY", "REVIEW_MAX_TOKENS")


def _load_dotenv(root: pathlib.Path) -> None:
    """Подхватываем только whitelisted ключи из <repo>/.env, чтобы ключ не надо
    было держать в ~/.zshrc даже при глобально установленном плагине.
    Реальное непустое окружение приоритетнее .env (пустое значение считаем как
    отсутствующее и перекрываем). Значения НЕ логируем. .env должен быть в
    .gitignore ревьюимого репо."""
    p = root / ".env"
    if not p.exists():
        return
    try:
        text = p.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return  # битый/бинарный .env не валит плагин
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, _, v = line.partition("=")
        k = k.strip()
        if k.startswith("export "):
            k = k[len("export "):].strip()
        if k not in _DOTENV_KEYS:
            continue
        if os.environ.get(k):  # реальное непустое значение из окружения побеждает
            continue
        v = v.strip().strip('"').strip("'")
        if v:
            os.environ[k] = v


# .env корня репозитория грузим до чтения конфигурации ниже (ключ + REVIEW_*).
_load_dotenv(_root())

# --- Модели панели ---------------------------------------------------------
# Слаги проверены по live API OpenRouter. effort: xhigh|high|medium|low|minimal|none.
# ВАЖНО: OpenRouter резервирует бюджет reasoning как процент от max_tokens
# (xhigh=95%, high=80%, medium=50%). Остаток идет на финальный ответ. При xhigh и
# скромном max_tokens на JSON-ответ остается слишком мало -> усеченный/битый JSON.
# Поэтому держим high у всех и даем MAX_TOKENS с запасом под review_md.
# temperature НЕ шлем: gpt-5.5 ее не принимает, остальным для ревью она не нужна.
MODELS: list[dict[str, Any]] = [
    {"id": "google/gemini-3.5-flash", "effort": "high"},
    {"id": "openai/gpt-5.5",          "effort": "high"},
    {"id": "z-ai/glm-5.1",            "effort": "high"},
    {"id": "qwen/qwen3.7-max",        "effort": "high"},
]

SEED = 7
HTTP_TIMEOUT = 240
PROJECT_DOCS = ["CLAUDE.md", "WORKPLAN.md", "HANDOFF.md"]

# Бюджет reasoning при high = 0.8 * max_tokens, остальное под ответ. 32000 -> ~6400
# токенов на JSON review_md, чего хватает на полный отзыв.
DEFAULT_MAX_TOKENS = 32000
# unanimous: PASS только если ВСЕ неснятые модели PASS (по умолчанию).
# majority: PASS если PASS у большинства неснятых. WAIVE считается нейтральным.
DEFAULT_POLICY = "unanimous"


def _max_tokens() -> int:
    """Читаем REVIEW_MAX_TOKENS в момент вызова (а не на импорте): .env репозитория
    грузится в run_panel и должен влиять, даже если MCP-сервер стартовал вне репо."""
    try:
        return int(os.environ.get("REVIEW_MAX_TOKENS") or DEFAULT_MAX_TOKENS)
    except ValueError:
        return DEFAULT_MAX_TOKENS


def _policy() -> str:
    return os.environ.get("REVIEW_POLICY") or DEFAULT_POLICY


def load_contract(root: pathlib.Path) -> str:
    """AGENTS.md как контракт ревьюера. Режем блоки, зовущие недоступные внешней
    модели тулы (GitNexus) и локальную инфру (Cursor Cloud).

    Отсутствие AGENTS.md - не баг кода, а отсутствие контракта: бросаем понятный
    FileNotFoundError, run_panel превратит его в чистый FAIL без вызовов API."""
    p = root / "AGENTS.md"
    if not p.exists():
        raise FileNotFoundError(
            f"AGENTS.md not found at {p}. Create it or set PROJECT_ROOT to the repo root."
        )
    txt = p.read_text(encoding="utf-8")
    txt = txt.split("<!-- gitnexus:start -->")[0]
    txt = txt.split("## Cursor Cloud specific instructions")[0]
    return txt.strip()


def _safe_read(root: pathlib.Path, rel: str) -> str:
    """Содержимое уходит в OpenRouter, поэтому жестко держим путь внутри
    PROJECT_ROOT: режем ../ и любые пути, уводящие за корень (resolve снимает и
    симлинки наружу).
    Бинарь/не-UTF8 не валит процесс, а помечается - run_panel не падает.
    Абсолютный путь допустим, если он внутри PROJECT_ROOT (его дают context-тулы);
    relative_to ниже сам отбраковывает все, что вне корня."""
    root_r = root.resolve()
    try:
        cand = (root_r / rel).resolve()
        cand.relative_to(root_r)
    except (ValueError, OSError):
        return "BLOCKED: outside PROJECT_ROOT"
    if not cand.exists():
        return "MISSING"
    try:
        return cand.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        return "BINARY/NON-UTF8 (skipped)"
    except OSError as e:
        return f"UNREADABLE: {type(e).__name__}"


def read_files(root: pathlib.Path, names: list[str]) -> str:
    out = []
    for rel in names:
        out.append(f"=== {rel} ===\n{_safe_read(root, rel)}")
    return "\n\n".join(out) if out else "(none provided)"


BRIDGE = (
    "You are one of several INDEPENDENT reviewers run in parallel. "
    "You CANNOT run commands or open files yourself. All available context is provided below. "
    "Judge strictly on it. If mandatory context required by AGENTS.md is absent, that is an "
    "evidence gap and you must return FAIL. Put your full review (AGENTS.md output format) into "
    "the review_md field. "
    # Литеральное слово 'json' (нижний регистр) обязательно в промте: Qwen/Alibaba
    # требует его при response_format, иначе 400 InvalidParameter. Заодно явная
    # инструкция формата для всех моделей.
    "Output must be valid json: respond ONLY with a single json object containing "
    "exactly the keys verdict, blocking_count, high_count and review_md."
)

RESPONSE_FORMAT = {
    "type": "json_schema",
    "json_schema": {
        "name": "panel_review",
        "strict": True,
        "schema": {
            "type": "object",
            "properties": {
                "verdict": {"type": "string", "enum": ["PASS", "FAIL", "WAIVE"]},
                "blocking_count": {"type": "integer"},
                "high_count": {"type": "integer"},
                "review_md": {"type": "string"},
            },
            "required": ["verdict", "blocking_count", "high_count", "review_md"],
            "additionalProperties": False,
        },
    },
}


async def _ask(client: httpx.AsyncClient, model: dict[str, Any], api_key: str,
               system: str, user: str, max_tokens: int) -> dict:
    body = {
        "model": model["id"],
        "max_tokens": max_tokens,
        "seed": SEED,  # снижает разброс финального sampling; для reasoning-моделей
                       # НЕ гарантирует полный детерминизм (цепочка рассуждений стохастична).
        "reasoning": {"effort": model["effort"], "exclude": True},
        "response_format": RESPONSE_FORMAT,
        # У моделей (особенно glm-5.1, qwen) много провайдеров на OpenRouter, и часть
        # НЕ умеет structured_outputs (json_schema strict). Без этого балансировщик
        # иногда уводит запрос на такого провайдера -> плавающий HTTP 400. require_parameters
        # оставляет только провайдеров, поддерживающих ВСЕ параметры запроса (в т.ч.
        # response_format), сохраняя при этом запас живучести. НЕ пиним одного провайдера:
        # это убило бы фейловер. См. openrouter.ai/docs/features/provider-routing.
        "provider": {"require_parameters": True},
        "messages": [
            {"role": "system", "content": system},
            {"role": "user", "content": user},
        ],
    }
    try:
        r = await client.post(
            OPENROUTER_URL,
            headers={
                "Authorization": f"Bearer {api_key}",
                "HTTP-Referer": REFERER,
                "X-Title": "claude-code-review-panel",
            },
            json=body,
        )
        r.raise_for_status()
        content = r.json()["choices"][0]["message"]["content"]
        data = json.loads(content)
        v = str(data.get("verdict", "")).upper()
        if v not in ("PASS", "FAIL", "WAIVE"):
            raise ValueError(f"bad verdict: {v!r}")
        return {
            "model": model["id"],
            "verdict": v,
            "blocking": int(data.get("blocking_count", 0)),
            "high": int(data.get("high_count", 0)),
            "review_md": data.get("review_md", ""),
        }
    except httpx.HTTPStatusError as e:
        # Различаем сетевые/биллинговые отказы, чтобы не искали баг в коде.
        code = e.response.status_code
        msg = {429: "RATE_LIMITED", 402: "INSUFFICIENT_CREDITS"}.get(code, f"HTTP {code}")
        return {
            "model": model["id"], "verdict": "FAIL", "blocking": 1, "high": 0,
            "review_md": f"REVIEWER ERROR: {msg}: {e}",
        }
    except Exception as e:
        # Fail-safe: упавший ревьюер (сеть, кривой JSON) НЕ дает PASS.
        return {
            "model": model["id"], "verdict": "FAIL", "blocking": 1, "high": 0,
            "review_md": f"REVIEWER ERROR ({type(e).__name__}): {e}",
        }


def _aggregate(results: list[dict], policy: str) -> str:
    """WAIVE нейтрален (ревьюер снял блокер по правилам контракта) и не учитывается.
    unanimous: PASS если все неснятые - PASS. majority: PASS если PASS у большинства."""
    active = [r for r in results if r["verdict"] != "WAIVE"]
    if not active:
        return "PASS"
    passes = [r for r in active if r["verdict"] == "PASS"]
    if policy == "majority":
        return "PASS" if len(passes) > len(active) / 2 else "FAIL"
    return "PASS" if len(passes) == len(active) else "FAIL"


def build_report(result: dict, task_ref: str = "unspecified") -> dict:
    """verification-report по схеме маркетплейса (schemas/verification-report.schema.json).
    Каждая модель = один check категории static (модельное code-review без запуска)."""
    checks = []
    for r in result["reviews"]:
        text = r.get("review_md") or ""
        details = text[:2000] + ("... [TRUNCATED]" if len(text) > 2000 else "")
        status = {"PASS": "pass", "WAIVE": "not_applicable"}.get(r["verdict"], "fail")
        checks.append({
            "name": f"cross-model review: {r['model']}",
            "category": "static",
            "status": status,
            "evidence_kind": "log",
            "details": details,
        })
    verdict = "pass" if result["verdict"] == "PASS" else "fail"
    reason = ("all panel models PASS" if verdict == "pass"
              else "not passed: " + ", ".join(result["not_passed"]))
    return {
        "task_ref": task_ref,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "verdict": verdict,
        "verdict_reason": reason,
        "checks": checks,
        "produced_by": "review-panel",
    }


def _gate_fail(reason: str, task_ref: str, policy: str) -> dict:
    """FAIL без вызова моделей (нет ключа / нет AGENTS.md). Отдельный валидный
    verification-report с одним check, чтобы не нарушать minItems схемы."""
    report = {
        "task_ref": task_ref,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "verdict": "fail",
        "verdict_reason": reason,
        "checks": [{
            "name": "review-panel preflight",
            "category": "static",
            "status": "fail",
            "evidence_kind": "log",
            "details": reason,
        }],
        "produced_by": "review-panel",
    }
    return {
        "verdict": "FAIL", "policy": policy, "passed": [], "waived": [],
        "not_passed": ["preflight"], "reviews": [], "report": report,
    }


def _persist(result: dict, root: pathlib.Path, report_path: pathlib.Path | None) -> dict:
    """Атомарная запись verification-report: пишем во временный файл и rename,
    чтобы потребитель (ai-scrum DoD) не наткнулся на частично записанный JSON."""
    rp = report_path or (root / ".review" / "review-panel-report.json")
    try:
        rp.parent.mkdir(parents=True, exist_ok=True)
        # Уникальный temp в той же директории: параллельные прогоны не затирают
        # друг другу запись, rename атомарен в пределах одной ФС.
        fd, tmp = tempfile.mkstemp(dir=str(rp.parent), prefix=rp.name + ".", suffix=".tmp")
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as fh:
                json.dump(result["report"], fh, ensure_ascii=False, indent=2)
            os.replace(tmp, rp)
        except Exception:
            pathlib.Path(tmp).unlink(missing_ok=True)
            raise
        result["report_path"] = str(rp)
    except Exception as e:
        result["report_path"] = f"WRITE FAILED: {type(e).__name__}: {e}"
    return result


async def run_panel(diff: str, code_paths: list[str] | None = None, evidence: str = "",
                    root: pathlib.Path | None = None, task_ref: str = "unspecified",
                    report_path: pathlib.Path | None = None) -> dict:
    root = root or _root()
    code_paths = code_paths or []
    _load_dotenv(root)  # подхватить ключ/настройки из <repo>/.env (даже если MCP стартовал вне репо)
    # policy/max_tokens читаем ЗДЕСЬ, после .env, а не на импорте - иначе .env-оверрайды не применятся.
    policy = _policy()
    max_tokens = _max_tokens()

    # Префлайт: без ключа и без контракта не тратим деньги на 4 вызова, отдаем clean FAIL.
    api_key = os.environ.get("OPENROUTER_API_KEY")
    if not api_key:
        return _persist(_gate_fail("OPENROUTER_API_KEY not set", task_ref, policy), root, report_path)
    try:
        contract = load_contract(root)
    except FileNotFoundError as e:
        return _persist(_gate_fail(str(e), task_ref, policy), root, report_path)

    system = contract + "\n\n" + BRIDGE
    user = (
        "=== PROJECT DOCS ===\n" + read_files(root, PROJECT_DOCS) + "\n\n"
        "=== RELEVANT CODE (full path, not only diff) ===\n" + read_files(root, code_paths) + "\n\n"
        "=== EVIDENCE (test logs / commit SHA / CI status) ===\n" + (evidence or "MISSING") + "\n\n"
        "=== DIFF ===\n" + diff
    )
    async with httpx.AsyncClient(timeout=HTTP_TIMEOUT) as client:
        results = await asyncio.gather(
            *[_ask(client, m, api_key, system, user, max_tokens) for m in MODELS]
        )

    result = {
        "verdict": _aggregate(results, policy),
        "policy": policy,
        "passed": [r["model"] for r in results if r["verdict"] == "PASS"],
        "waived": [r["model"] for r in results if r["verdict"] == "WAIVE"],
        "not_passed": [r["model"] for r in results if r["verdict"] == "FAIL"],
        "reviews": results,
    }
    result["report"] = build_report(result, task_ref)
    return _persist(result, root, report_path)
