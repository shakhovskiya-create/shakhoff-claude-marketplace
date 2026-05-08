#!/usr/bin/env bash
# PostToolUse hook (Edit|Write). Optional auto-format.
#
# OPT-IN: runs only when SOLO_SDLC_AUTOFORMAT is truthy (1/true/yes) OR
# .solo-sdlc-autoformat marker file exists in project root. Default: no-op.
#
# Reads JSON from stdin (Claude Code hook contract).

set -euo pipefail

INPUT="$(cat)"
FILE_PATH="$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // empty' 2>/dev/null || echo "")"

[ -n "$FILE_PATH" ] || exit 0
[ -f "$FILE_PATH" ] || exit 0

# Opt-in gate
AUTOFORMAT_ENV="${SOLO_SDLC_AUTOFORMAT:-}"
case "$AUTOFORMAT_ENV" in
  1|true|TRUE|yes|YES) ENABLED=1 ;;
  *) ENABLED=0 ;;
esac
if [ "$ENABLED" = "0" ] && [ ! -f ".solo-sdlc-autoformat" ]; then
    exit 0
fi

# Use `--` separator to be safe with paths starting with `-`.
case "$FILE_PATH" in
  *.go)
    command -v gofmt >/dev/null && gofmt -w -- "$FILE_PATH" 2>/dev/null || true
    command -v goimports >/dev/null && goimports -w -- "$FILE_PATH" 2>/dev/null || true
    ;;
  *.py)
    command -v ruff >/dev/null && ruff format -- "$FILE_PATH" 2>/dev/null || true
    command -v ruff >/dev/null && ruff check --fix -- "$FILE_PATH" 2>/dev/null || true
    ;;
  *.ts|*.tsx|*.js|*.jsx|*.vue|*.svelte)
    command -v prettier >/dev/null && prettier --write -- "$FILE_PATH" 2>/dev/null || true
    command -v eslint >/dev/null && eslint --fix -- "$FILE_PATH" 2>/dev/null || true
    ;;
  *.json|*.yml|*.yaml|*.html|*.css|*.scss)
    # NB: .md intentionally excluded — prettier reformats user's markdown.
    command -v prettier >/dev/null && prettier --write -- "$FILE_PATH" 2>/dev/null || true
    ;;
  *.rs)
    command -v rustfmt >/dev/null && rustfmt -- "$FILE_PATH" 2>/dev/null || true
    ;;
  *.sql)
    command -v sqlfluff >/dev/null && sqlfluff fix -- "$FILE_PATH" 2>/dev/null || true
    ;;
esac

exit 0
