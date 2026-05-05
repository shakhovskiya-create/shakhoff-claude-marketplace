#!/usr/bin/env bash
# PostToolUse hook - runs after every Write or Edit
# Auto-formats files based on extension. No token cost, deterministic.

set -e

# Read the tool input from stdin
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // empty')

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Skip if file doesn't exist (might be a delete)
if [ ! -f "$FILE_PATH" ]; then
  exit 0
fi

# Format based on extension
case "$FILE_PATH" in
  *.go)
    command -v gofmt >/dev/null && gofmt -w "$FILE_PATH" 2>/dev/null || true
    command -v goimports >/dev/null && goimports -w "$FILE_PATH" 2>/dev/null || true
    ;;
  *.py)
    command -v ruff >/dev/null && ruff format "$FILE_PATH" 2>/dev/null || true
    command -v ruff >/dev/null && ruff check --fix "$FILE_PATH" 2>/dev/null || true
    ;;
  *.ts|*.tsx|*.js|*.jsx|*.vue|*.svelte)
    command -v prettier >/dev/null && prettier --write "$FILE_PATH" 2>/dev/null || true
    command -v eslint >/dev/null && eslint --fix "$FILE_PATH" 2>/dev/null || true
    ;;
  *.json|*.yml|*.yaml|*.md|*.html|*.css|*.scss)
    command -v prettier >/dev/null && prettier --write "$FILE_PATH" 2>/dev/null || true
    ;;
  *.rs)
    command -v rustfmt >/dev/null && rustfmt "$FILE_PATH" 2>/dev/null || true
    ;;
  *.sql)
    command -v sqlfluff >/dev/null && sqlfluff fix "$FILE_PATH" 2>/dev/null || true
    ;;
esac

exit 0
