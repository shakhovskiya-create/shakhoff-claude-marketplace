# sdlc-audit

Глубокий разовый SDLC-аудит проекта от архитектуры до бизнес-логики.

**Версия**: 0.1.0
**Языки**: Python, JavaScript/TypeScript, Go
**Lifecycle**: разовый аудит (не continuous)

## Что делает

Проводит полный аудит проекта по 7 фазам SDLC:

1. **Architecture** - C4 reverse-engineering, ADR coverage, layering, cycles, deep modules
2. **Domain logic** - DDD bounded contexts, anaemic models, invariants, primitive obsession
3. **Code quality** - SOLID, complexity, duplication, dead code (с SAST tools)
4. **Tests** - coverage, mutation score, pyramid, AAA, naming
5. **Security** - SAST, secrets, OWASP, CVEs, auth/authz
6. **Documentation** - drift detection, ADR coverage, examples validation
7. **Deployment** - CI/CD, IaC, container security, secrets management

Результат - папка `docs/audit/<timestamp>/` с:
- Структурированными findings по severity
- Actionable backlog с готовыми fix prompts
- Executive summary для не-разработчика
- Numerical metrics

И возможность применить фиксы через `/audit:fix`.

## Когда использовать

- **Onboarding на legacy проект** - получили проект в наследство, надо разобраться
- **Health check активного проекта** - раз в N месяцев, найти drift
- **Pre-merge для крупных фич** - проверить что не сломали архитектуру
- **Перед сменой архитектуры** - снять снимок текущего состояния

## Установка

См. [INSTALL.md](INSTALL.md).

## Команды

| Команда | Назначение |
|---------|------------|
| `/audit:full [--depth=...]` | Полный аудит всех фаз |
| `/audit:architecture` | Только архитектурный аудит |
| `/audit:domain` | Только аудит бизнес-логики |
| `/audit:code` | Только аудит качества кода |
| `/audit:tests` | Только аудит тестов |
| `/audit:security` | Только security аудит |
| `/audit:docs` | Только аудит документации |
| `/audit:deploy` | Только аудит deployment |
| `/audit:fix <id\|next\|all>` | Применить фикс из backlog |
| `/audit:status` | Показать статус последнего аудита |
| `/audit:codex <what>` | Запросить второе мнение от Codex CLI |

## Depth модель

- `--depth=quick` (~5-10 минут) - обзорный pass, без SAST tools, без mutation testing
- `--depth=standard` (~30-60 минут, default) - все фазы со всеми tools без deep dive
- `--depth=deep` (~2-4 часа) - standard + детальный анализ + property-based test suggestions

## Языки и tooling

### Python
- ruff, mypy, bandit, pip-audit, radon, vulture, mutmut, detect-secrets, gitleaks

### JavaScript / TypeScript
- ESLint, tsc, vitest/jest coverage, knip, retire.js, npm audit, Stryker, madge

### Go
- golangci-lint, gosec, govulncheck, staticcheck, gocyclo, deadcode, go-mutesting

Tools запускаются если установлены. Если нет - в отчёт добавляется секция "Missing tools" с инструкциями по установке.

## Формат findings

Каждое finding имеет:
- **id** - уникальный (BLOCKER-001, CRITICAL-001, etc.)
- **severity** - BLOCKER/CRITICAL/HIGH/MEDIUM/LOW/INFO
- **phase** - какая фаза нашла
- **evidence** - конкретные файлы:строки
- **impact** - что произойдёт если не починить
- **fix_prompt** - готовая инструкция для `/audit:fix`
- **verification_checklist** - объективные проверки фикса
- **effort** - XS/S/M/L/XL
- **risk_if_ignored** - HIGH/MEDIUM/LOW

## Конфигурация

Опционально, в корне проекта `audit.config.yaml`:

```yaml
scope:
  exclude:
    - "scripts/legacy_*.py"
    - "**/migrations/*.py"

depth:
  default: standard

severity_overrides:
  - rule: "bandit:B101"
    severity: LOW

thresholds:
  coverage:
    statement_min: 70
```

См. полный шаблон: [templates/audit-config.template.yaml](templates/audit-config.template.yaml).

## Codex integration

Команда `/audit:codex` вызывает Codex CLI как независимого ревьюера. **Требует** установки [openai/codex-plugin-cc](https://github.com/openai/codex-plugin-cc).

В РФ окружении (геоблок Codex API) - автоматический fallback на DeepSeek-V4 через OpenRouter (через aider).

Вызов **не автоматический** - только по явной команде `/audit:codex <что-проверить>`.

## Storage отчётов

По умолчанию - `docs/audit/<YYYY-MM-DD-HHmm>/` в корне проекта (коммитится в git).

Это даёт:
- Историю аудитов в git
- Возможность сравнивать снимки во времени
- Visibility для команды

Для exclusion из git добавь `docs/audit/` в `.gitignore` (если не хочешь публичную историю).

## Чего плагин НЕ делает

- **Не блокирует ничего** - это разовый аудит, не gate
- **Не интегрирован с CI** (можно прикрутить отдельно)
- **Не делает continuous monitoring**
- **Не правит код сам** - находит и описывает; фикс через `/audit:fix`
- **Не делает performance audit** (отдельная дисциплина)
- **Не делает UX/accessibility audit** (отдельная дисциплина)

## Структура

```
sdlc-audit/
├── .claude-plugin/plugin.json
├── commands/                  # 11 slash-команд
├── skills/                    # 14 skills (методология + tooling)
├── agents/                    # 8 subagents (по одному на фазу + codex)
├── templates/                 # шаблоны отчётов и конфига
├── README.md
└── INSTALL.md
```

## Self-audit

Этот плагин может проводить аудит самого себя:

```bash
cd plugins/sdlc-audit
/audit:full --depth=quick
```

Это часть нашей дисциплины самопроверки.

## Зависимости от других компонентов

- **Optional**: [openai/codex-plugin-cc](https://github.com/openai/codex-plugin-cc) для команды `/audit:codex`
- **Optional**: skill `tdd` из любого совместимого kit'а для TDD цикла в `/audit:fix`. Без него фикс применяется напрямую с обязательным запуском тестов до и после.

Без этих зависимостей плагин работает, просто меньше features (нет Codex review, фиксы без TDD цикла).

## Лицензия

MIT.
