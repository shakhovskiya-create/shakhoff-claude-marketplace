#!/usr/bin/env bash
# post-tool-use-tracker.sh
#
# PostToolUse hook (any tool). Silent observer; always exits 0.
# Logs tool usage to .sprints/active/tool-history.log for checkin/retro audit.

set -uo pipefail

# shellcheck source=_lib.sh
. "$(dirname "$0")/_lib.sh"

read_hook_input

ACTIVE_DIR=".sprints/active"
TOOL_HISTORY="$ACTIVE_DIR/tool-history.log"
STATE_FILE="$ACTIVE_DIR/_state.json"

[ -d "$ACTIVE_DIR" ] || exit 0

TOOL_NAME="$(hook_field '.tool_name')"
[ -z "$TOOL_NAME" ] && TOOL_NAME="unknown"

# Cheap input summary: take command (Bash) or file_path (Edit/Write) or first 200 chars
TOOL_INPUT_SUMMARY="$(hook_field '.tool_input.command')"
[ -z "$TOOL_INPUT_SUMMARY" ] && TOOL_INPUT_SUMMARY="$(hook_field '.tool_input.file_path')"
[ -z "$TOOL_INPUT_SUMMARY" ] && TOOL_INPUT_SUMMARY="$(hook_field '.tool_input | tostring')"
TOOL_INPUT_SUMMARY="$(printf '%s' "$TOOL_INPUT_SUMMARY" | tr '\n' ' ' | head -c 200)"

ACTIVE_TASK="none"
ACTIVE_SPRINT="none"
if [ -f "$STATE_FILE" ]; then
    ACTIVE_TASK="$(jq -r '.active_task // "none"' "$STATE_FILE" 2>/dev/null || echo "none")"
    ACTIVE_SPRINT="$(jq -r '.active_sprint // "none"' "$STATE_FILE" 2>/dev/null || echo "none")"
fi

TIMESTAMP="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

# Sanitize quotes in summary to keep log line single-quoted-clean
SAFE_INPUT="$(printf '%s' "$TOOL_INPUT_SUMMARY" | tr "'" '_')"

{
    echo "[$TIMESTAMP] sprint=$ACTIVE_SPRINT task=$ACTIVE_TASK tool=$TOOL_NAME input='$SAFE_INPUT'"
} >> "$TOOL_HISTORY" 2>/dev/null || true

exit 0
