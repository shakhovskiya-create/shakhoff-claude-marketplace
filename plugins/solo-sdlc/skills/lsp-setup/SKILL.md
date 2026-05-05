---
name: lsp-setup
description: Configure Language Server Protocol (LSP) for the project's languages so Claude Code can use real diagnostics, auto-completion, and refactoring tools. Use this skill when starting a new project or when joining an existing one without LSP configured. Triggers when user mentions LSP, language server, diagnostics, or when Claude is making type errors that an LSP would catch.
---

# LSP Setup Skill

## Why LSP Matters

Without LSP, Claude relies on pattern matching to detect errors. With LSP, Claude gets the same diagnostics that a human IDE shows: type errors, unresolved imports, unused variables, deprecated APIs. This dramatically reduces "looks right but doesn't compile" output.

## When to Trigger

- New project bootstrap
- Joining a project without LSP config
- When Claude is repeatedly producing code with type errors
- Before any large refactor (LSP-driven rename is much safer)

## Per-Language Setup

### Python

```bash
# Install pyright (Microsoft's LSP)
pip install pyright

# Or via npm:
npm install -g pyright

# Project config: pyrightconfig.json
cat > pyrightconfig.json <<EOF
{
  "include": ["src", "tests"],
  "exclude": ["**/node_modules", "**/__pycache__", ".venv"],
  "typeCheckingMode": "strict",
  "useLibraryCodeForTypes": true,
  "reportMissingImports": true,
  "reportMissingTypeStubs": false,
  "pythonVersion": "3.12"
}
EOF
```

For runtime checking AND extra rules:
```bash
pip install ruff mypy

# .mypy.ini or pyproject.toml [tool.mypy]
# strict = true
# ignore_missing_imports = true
```

Run: `pyright .` and `mypy .` and `ruff check .`. All three should be clean.

### Go

Go has `gopls` built-in via tooling.

```bash
# Install
go install golang.org/x/tools/gopls@latest

# Editor will pick it up automatically
# For CI/manual:
go vet ./...
gopls check ./...
```

Add `golangci-lint` for richer rules:
```bash
# Install
brew install golangci-lint   # mac
# Or curl... | sh

# .golangci.yml minimal good defaults:
cat > .golangci.yml <<EOF
linters:
  enable:
    - errcheck
    - gosimple
    - govet
    - ineffassign
    - staticcheck
    - unused
    - revive
    - gosec
    - bodyclose
    - misspell
    - prealloc
    - unconvert
    - unparam

linters-settings:
  revive:
    rules:
      - name: var-naming
      - name: error-return
      - name: error-naming
      - name: exported

issues:
  max-issues-per-linter: 0
  max-same-issues: 0
EOF

# Run
golangci-lint run
```

### TypeScript / JavaScript

```bash
# tsconfig.json with strict mode
cat > tsconfig.json <<EOF
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true,
    "noImplicitOverride": true,
    "exactOptionalPropertyTypes": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve"
  },
  "include": ["src", "tests"],
  "exclude": ["node_modules", "dist", "build"]
}
EOF

# ESLint with sensible defaults
npm install --save-dev eslint @typescript-eslint/parser @typescript-eslint/eslint-plugin

# Run
tsc --noEmit
eslint .
```

### Vue 3

In addition to TypeScript above:
```bash
npm install --save-dev @vue/tsc

# Run
vue-tsc --noEmit
```

For Volar-style checks in CI.

### Django / Python (web)

```bash
# Add django-stubs for ORM type info
pip install django-stubs

# pyrightconfig.json or mypy:
# extra_paths = ["./src"]
# stubs = ["django-stubs"]
```

### Rust

```bash
# rust-analyzer is built into VS Code Rust extensions. CLI:
rustup component add rust-analyzer

# Linting + format:
cargo clippy -- -D warnings
cargo fmt --check
```

## Wiring LSP into Claude's Workflow

Claude Code uses Bash to run these tools. The CLAUDE.md should list the project's "verify" commands so Claude knows what to run:

```markdown
## Project verification commands (in CLAUDE.md)

```bash
# Lint + types (must be clean before commit)
make lint    # which runs:
             #   pyright . && mypy . && ruff check .
             # OR for Go:
             #   golangci-lint run && go vet ./...
             # OR for TS:
             #   tsc --noEmit && eslint .

# Tests
make test
```
```

Claude will run `make lint` and `make test` between TDD cycles automatically.

## Pre-commit Hook

Wire LSP into pre-commit so even manual commits are checked:

```bash
# Install pre-commit
pip install pre-commit
# or
brew install pre-commit

# .pre-commit-config.yaml
cat > .pre-commit-config.yaml <<EOF
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-added-large-files

  - repo: https://github.com/charliermarsh/ruff-pre-commit
    rev: v0.6.0
    hooks:
      - id: ruff
      - id: ruff-format

  - repo: local
    hooks:
      - id: typecheck
        name: type check
        entry: bash -c 'pyright . || mypy .'
        language: system
        pass_filenames: false
EOF

pre-commit install
```

## Reading LSP Output

When Claude runs LSP and sees errors, it should treat them like compiler errors: stop and fix. Not warnings - errors.

Common pattern after a code change:
1. Write code
2. Run `make lint` (or equivalent)
3. If errors: read errors, fix them, repeat
4. If clean: continue to test

## Anti-patterns

- **Disabling type checks to make code run.** If `# type: ignore` shows up, it should have a comment explaining why.
- **`@ts-expect-error` without a date or ticket reference.**
- **Configuring `lint:soft` and `lint:strict` modes.** Have one. Make it strict.
- **Runtime type checks instead of static.** Use static everywhere static works. Runtime (zod, pydantic) for boundaries (HTTP, DB, files).

## Recommendations

After setting up LSP, output:
- LSP rules that frequently fire (consider adjusting them or fixing the patterns)
- Files that have `# type: ignore` clusters (technical debt to address)
- Project areas with weak typing (Any, interface{}, unknown) - prioritize for type backfill
- Editor integration tips for the user's main editor
