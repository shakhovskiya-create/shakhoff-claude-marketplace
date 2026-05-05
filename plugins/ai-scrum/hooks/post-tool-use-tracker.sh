#!/usr/bin/env bash
# post-tool-use-tracker.sh
#
# Hook fired after every tool call.
# 
# Silently logs tool usage to .sprints/active/tool-history.log for:
# - checkin-validator honesty checks
# - retrospective accurate timing
# - audit trail
#
# Always exits 0 - never fails (silent observer).

set -euo pipefail

ACTIVE_DIR=".sprints/active"
TOOL_HISTORY="$ACTIVE_DIR/tool-history.log"

# Skip if no active sprint
if [ ! -d "$ACTIVE_DIR" ]; then
    exit 0
fi

# Get tool details (passed by Claude Code)
TOOL_NAME="${1:-unknown}"
TOOL_INPUT="${2:-}"
TOOL_OUTPUT_STATUS="${3:-success}"
TOOL_DURATION_MS="${4:-0}"

# Get current state
STATE_FILE="$ACTIVE_DIR/_state.json"
ACTIVE_TASK="none"
ACTIVE_SPRINT="none"
if [ -f "$STATE_FILE" ]; then
    ACTIVE_TASK=$(jq -r '.active_task // "none"' "$STATE_FILE" 2>/dev/null || echo "none")
    ACTIVE_SPRINT=$(jq -r '.active_sprint // "none"' "$STATE_FILE" 2>/dev/null || echo "none")
fi

# Build log entry
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Truncate input/output for log size
TRUNC_INPUT=$(echo "$TOOL_INPUT" | head -c 200 | tr '\n' ' ')

# Append to log (atomic-ish single line)
{
    echo "[$TIMESTAMP] sprint=$ACTIVE_SPRINT task=$ACTIVE_TASK tool=$TOOL_NAME status=$TOOL_OUTPUT_STATUS duration_ms=$TOOL_DURATION_MS input='$TRUNC_INPUT'"
} >> "$TOOL_HISTORY" 2>/dev/null || true

# Always succeed - we're a silent observer
exit 0
