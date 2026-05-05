---
name: language-detector
description: "Detect languages and frameworks used in a project to select appropriate audit tooling. Returns detection report with language stats, frameworks, and suggested tools per language."
---

# Language Detector

Определяет языки и фреймворки в проекте для выбора правильного tooling.

## Когда применять

- В начале аудита, чтобы выбрать какие SAST/test tools запускать
- Когда нужно понять multi-language structure проекта

## Detection strategy

### 1. File-based detection

Подсчитать файлы по расширениям, исключая стандартные ignore patterns:

**Exclude patterns** (всегда):
- `node_modules/`, `vendor/`, `__pycache__/`, `.venv/`, `venv/`, `target/`
- `dist/`, `build/`, `coverage/`, `.next/`, `.nuxt/`
- `*.min.js`, `*.min.css`
- `migrations/` (для Django - могут раздуть статистику)

**Расширения по языкам**:
- Python: `.py` (но не `setup.py`, `conftest.py` если только они)
- JavaScript: `.js`, `.jsx`, `.mjs`, `.cjs`
- TypeScript: `.ts`, `.tsx`
- Go: `.go`
- Rust: `.rs`
- Java: `.java`
- Kotlin: `.kt`, `.kts`

### 2. Manifest-based detection

Парсить manifest файлы:

- `pyproject.toml` / `setup.py` / `requirements.txt` / `Pipfile` → Python
- `package.json` → JS/TS (определить TypeScript по наличию `tsconfig.json` или `typescript` в deps)
- `go.mod` → Go
- `Cargo.toml` → Rust
- `pom.xml` / `build.gradle` → Java/Kotlin

### 3. Framework detection

Парсить dependencies из manifest файлов:

**Python frameworks**:
- `django` → Django
- `fastapi` → FastAPI
- `flask` → Flask
- `pydantic` → Pydantic
- `sqlalchemy` → SQLAlchemy
- `pytest` → pytest (test runner)

**JS/TS frameworks**:
- `react` → React
- `vue` → Vue
- `next` → Next.js
- `vite` → Vite (build tool)
- `vitest` → Vitest (test runner)
- `jest` → Jest
- `express` → Express
- `nestjs` → NestJS
- `antd` → Ant Design

**Go frameworks**:
- `github.com/gin-gonic/gin` → Gin
- `github.com/labstack/echo` → Echo
- `github.com/gofiber/fiber` → Fiber
- `gorm.io/gorm` → GORM

### 4. Tool availability check

Для каждого определённого языка - проверить наличие соответствующих tools в системе:

**Python**: `ruff`, `mypy`, `pytest`, `bandit`, `radon`, `mutmut`
**JS/TS**: `eslint`, `tsc`, `vitest`/`jest`, `stryker`, `npm`, `pnpm`
**Go**: `go`, `golangci-lint`, `gosec`, `staticcheck`

Через bash: `which <tool>` или эквивалент.

### 5. Project type detection

Подсказки о type проекта (для приоритизации в аудите):

- **Web backend**: наличие framework + наличие routes/views/handlers
- **Web frontend**: package.json с react/vue/svelte
- **CLI tool**: один main файл, нет web framework
- **Library**: pyproject.toml/package.json без entry-points server'ов
- **Monorepo**: множественные package.json или подкаталоги с manifest файлами

## Output format

Возвращать JSON структуру (для использования другими skills):

```json
{
  "primary_language": "python",
  "languages": {
    "python": {
      "files": 234,
      "lines": 18450,
      "percentage": 65
    },
    "typescript": {
      "files": 67,
      "lines": 4280,
      "percentage": 30
    },
    "javascript": {
      "files": 12,
      "lines": 480,
      "percentage": 5
    }
  },
  "frameworks": {
    "python": ["django", "drf", "celery", "pytest"],
    "typescript": ["react", "vite", "antd", "vitest"]
  },
  "project_type": "web-fullstack",
  "monorepo": false,
  "tools_available": {
    "ruff": true,
    "mypy": true,
    "pytest": true,
    "bandit": false,
    "eslint": true,
    "stryker": false
  },
  "tools_missing": [
    "bandit (Python SAST)",
    "stryker (JS/TS mutation testing)"
  ]
}
```

## Приоритизация audit strategy

На основе detection результата:

- Если **multi-language** → запускать tooling для каждого языка независимо, отчёты per-language секции
- Если **monorepo** → возможно scope per package (если slug проекта содержит `apps/`, `packages/`)
- Если **tools missing** → в финальный отчёт добавлять recommendations по установке

## Execution

В bash через что-то вроде:

```bash
# Quick file count
find . -name "*.py" -not -path "*/node_modules/*" -not -path "*/.venv/*" | wc -l
find . -name "*.ts" -not -path "*/node_modules/*" | wc -l
find . -name "*.go" -not -path "*/vendor/*" | wc -l

# Manifests
ls pyproject.toml setup.py requirements.txt 2>/dev/null
ls package.json 2>/dev/null
ls go.mod 2>/dev/null

# Tools
for tool in ruff mypy pytest bandit eslint tsc vitest jest stryker golangci-lint gosec; do
  command -v "$tool" >/dev/null 2>&1 && echo "$tool: available" || echo "$tool: missing"
done
```

Записать результат в `docs/audit/<TS>/_language-detection.json` для использования другими skills.
