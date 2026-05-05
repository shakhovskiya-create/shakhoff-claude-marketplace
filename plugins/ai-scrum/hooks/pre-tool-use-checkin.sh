#!/usr/bin/env bash
# pre-tool-use-checkin.sh
# 
# Hook fired before Bash/Edit/Write/Create tool calls.
# 
# Behavior:
# - If no active sprint - exit 0 (allow, not relevant)
# - If active sprint and last checkin > grace_period - WARN or BLOCK based on strictness
# - Strict mode (default): BLOCK with exit 1
# - Lenient mode: WARN with exit 2
# - Permissive mode: silent, exit 0

set -euo pipefail

ACTIVE_DIR=".sprints/active"
STATE_FILE="$ACTIVE_DIR/_state.json"
CONFIG_FILE=".sprints/config.yaml"
DEFAULT_CONFIG="config/default.config.yaml"

# Tool name passed by Claude Code as first arg
TOOL_NAME="${1:-unknown}"
TOOL_INPUT="${2:-}"

# Check if active sprint exists
if [ ! -f "$STATE_FILE" ]; then
    # No active sprint - allow
    exit 0
fi

# Read state
ACTIVE_TASK=$(jq -r '.active_task // empty' "$STATE_FILE" 2>/dev/null || echo "")
LAST_CHECKIN=$(jq -r '.last_checkin // empty' "$STATE_FILE" 2>/dev/null || echo "")
ACTIVE_SPRINT_PHASE=$(jq -r '.phase // empty' "$STATE_FILE" 2>/dev/null || echo "")

# If sprint not in execution phase - allow (planning, review, etc.)
if [ "$ACTIVE_SPRINT_PHASE" != "execution" ]; then
    exit 0
fi

# If no active task - allow (between tasks)
if [ -z "$ACTIVE_TASK" ]; then
    exit 0
fi

# Get strictness level
STRICTNESS="strict"  # default
if [ -f "$CONFIG_FILE" ]; then
    STRICTNESS=$(grep -E "^strictness:" "$CONFIG_FILE" 2>/dev/null | awk '{print $2}' || echo "strict")
fi

# Get grace period (minutes)
GRACE_PERIOD_MIN=5
if [ -f "$CONFIG_FILE" ]; then
    GRACE_PERIOD_MIN=$(grep -E "checkin_warning_after_minutes:" "$CONFIG_FILE" 2>/dev/null | awk '{print $2}' || echo "5")
fi

# Check time since last checkin
if [ -n "$LAST_CHECKIN" ]; then
    # Convert to seconds
    LAST_TS=$(date -d "$LAST_CHECKIN" +%s 2>/dev/null || echo "0")
    NOW_TS=$(date +%s)
    ELAPSED_SEC=$((NOW_TS - LAST_TS))
    ELAPSED_MIN=$((ELAPSED_SEC / 60))
    
    if [ "$ELAPSED_MIN" -lt "$GRACE_PERIOD_MIN" ]; then
        # Within grace period - allow silently
        exit 0
    fi
else
    # No checkin yet for this task - first action
    # Allow first tool use без checkin (executor will checkin after first action)
    ELAPSED_MIN=0
fi

# Past grace period - apply strictness
case "$STRICTNESS" in
    strict)
        cat <<EOF >&2

╔════════════════════════════════════════════════════════════════╗
║                 SPRINT DISCIPLINE: BLOCKED                    ║
╠════════════════════════════════════════════════════════════════╣
║                                                                ║
║  No checkin in last $ELAPSED_MIN minutes (grace period: $GRACE_PERIOD_MIN min).
║                                                                ║
║  Active task: $ACTIVE_TASK
║  Tool attempted: $TOOL_NAME
║                                                                ║
║  Resolution:                                                   ║
║    /sprint:checkin "describe what you've been working on"      ║
║                                                                ║
║  Or if step took unexpectedly long:                            ║
║    /sprint:checkin "took longer than expected: <reason>"       ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
EOF
        exit 1
        ;;
    
    lenient)
        cat <<EOF >&2

⚠ WARN: No checkin in last $ELAPSED_MIN minutes (active task: $ACTIVE_TASK).
  Consider: /sprint:checkin "your progress description"
  Continuing in lenient mode...

EOF
        exit 2
        ;;
    
    permissive|*)
        # Silent
        exit 0
        ;;
esac
