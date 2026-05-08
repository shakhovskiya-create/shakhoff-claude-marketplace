#!/usr/bin/env bash
# pre-tool-use-checkin.sh
#
# PreToolUse hook (Bash|Edit|Write|Create).
#
# Receives JSON via stdin (Claude Code hook contract):
#   {"tool_name": "...", "tool_input": {...}, "session_id": "...", "cwd": "..."}
#
# Behavior:
# - No active sprint → exit 0 (allow)
# - Active sprint, last checkin within grace period → exit 0
# - Past grace period: strict=BLOCK(1), lenient=WARN(2), permissive=allow(0)

set -uo pipefail

# shellcheck source=_lib.sh
. "$(dirname "$0")/_lib.sh"

read_hook_input

ACTIVE_DIR=".sprints/active"
STATE_FILE="$ACTIVE_DIR/_state.json"

[ -f "$STATE_FILE" ] || exit 0

TOOL_NAME="$(hook_field '.tool_name')"
[ -z "$TOOL_NAME" ] && TOOL_NAME="unknown"

ACTIVE_TASK="$(jq -r '.active_task // empty' "$STATE_FILE" 2>/dev/null || echo "")"
LAST_CHECKIN="$(jq -r '.last_checkin // empty' "$STATE_FILE" 2>/dev/null || echo "")"
PHASE="$(jq -r '.phase // empty' "$STATE_FILE" 2>/dev/null || echo "")"

[ "$PHASE" = "execution" ] || exit 0
[ -n "$ACTIVE_TASK" ] || exit 0

GRACE_MIN="$(read_grace_minutes)"
STRICTNESS="$(read_strictness)"

if [ -n "$LAST_CHECKIN" ]; then
    LAST_TS="$(to_epoch "$LAST_CHECKIN")"
    NOW_TS="$(date +%s)"
    ELAPSED_MIN=$(( (NOW_TS - LAST_TS) / 60 ))
    [ "$LAST_TS" = "0" ] && ELAPSED_MIN=0
    if [ "$ELAPSED_MIN" -lt "$GRACE_MIN" ]; then
        exit 0
    fi
else
    # First action in task — allow.
    exit 0
fi

case "$STRICTNESS" in
    strict)
        cat <<EOF >&2

╔════════════════════════════════════════════════════════════════╗
║                 SPRINT DISCIPLINE: BLOCKED                     ║
╠════════════════════════════════════════════════════════════════╣
║  No checkin in last ${ELAPSED_MIN} minutes (grace ${GRACE_MIN} min).
║  Active task: ${ACTIVE_TASK}
║  Tool attempted: ${TOOL_NAME}
║
║  Resolution:
║    /sprint:checkin "describe what you've been working on"
║
║  Or if step took unexpectedly long:
║    /sprint:checkin "took longer than expected: <reason>"
╚════════════════════════════════════════════════════════════════╝
EOF
        exit 1
        ;;
    lenient)
        cat <<EOF >&2

⚠ WARN: No checkin in last ${ELAPSED_MIN} minutes (active task: ${ACTIVE_TASK}).
  Consider: /sprint:checkin "your progress description"
  Continuing in lenient mode...

EOF
        exit 2
        ;;
    permissive|*)
        exit 0
        ;;
esac
