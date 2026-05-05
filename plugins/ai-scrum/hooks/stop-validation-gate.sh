#!/usr/bin/env bash
# stop-validation-gate.sh
#
# Hook fired when agent attempts to send final response to user.
# 
# HARD GATE - prevents agent from concluding task while sprint state inconsistent.
#
# Blocks if:
# - Active sprint with unfinished tasks
# - Active sprint failed DoD validation
# - Sprint complete but retrospective missing
# - HANDOFF.md not updated as required by DoD
#
# Configurable via strictness:
# - strict: BLOCK on any inconsistency
# - lenient: BLOCK only on major issues (DoD failed, missing retrospective)
# - permissive: BLOCK only on catastrophic state

set -euo pipefail

ACTIVE_DIR=".sprints/active"
STATE_FILE="$ACTIVE_DIR/_state.json"
CONFIG_FILE=".sprints/config.yaml"

# Skip if no active sprint
if [ ! -f "$STATE_FILE" ]; then
    exit 0
fi

# Read state
ACTIVE_SPRINT=$(jq -r '.active_sprint // empty' "$STATE_FILE" 2>/dev/null || echo "")
PHASE=$(jq -r '.phase // empty' "$STATE_FILE" 2>/dev/null || echo "")
TASK_CYCLE_STATUS=$(jq -r '.task_cycle_status // empty' "$STATE_FILE" 2>/dev/null || echo "")

# If task cycle complete - allow stop
if [ "$TASK_CYCLE_STATUS" = "complete" ] || [ "$TASK_CYCLE_STATUS" = "cancelled" ]; then
    exit 0
fi

# If we're between phases - check inconsistencies
ISSUES=()

# Get strictness
STRICTNESS="strict"
if [ -f "$CONFIG_FILE" ]; then
    STRICTNESS=$(grep -E "^strictness:" "$CONFIG_FILE" 2>/dev/null | awk '{print $2}' || echo "strict")
fi

# Check 1: Active sprint not properly closed
if [ -n "$ACTIVE_SPRINT" ] && [ "$PHASE" = "execution" ]; then
    # Sprint is still running
    SPRINT_STATUS=$(jq -r ".sprints[\"$ACTIVE_SPRINT\"].status // empty" "$STATE_FILE" 2>/dev/null || echo "")
    
    if [ "$SPRINT_STATUS" != "complete" ] && [ "$SPRINT_STATUS" != "cancelled" ]; then
        ISSUES+=("Sprint $ACTIVE_SPRINT is in execution phase but not closed (use /sprint:complete or /sprint:cancel)")
    fi
fi

# Check 2: Sprint claims complete but DoD failed
if [ -n "$ACTIVE_SPRINT" ]; then
    DOD_STATUS=$(jq -r ".sprints[\"$ACTIVE_SPRINT\"].dod_status // empty" "$STATE_FILE" 2>/dev/null || echo "")
    SPRINT_STATUS=$(jq -r ".sprints[\"$ACTIVE_SPRINT\"].status // empty" "$STATE_FILE" 2>/dev/null || echo "")
    
    if [ "$SPRINT_STATUS" = "complete" ] && [ "$DOD_STATUS" = "failed" ]; then
        ISSUES+=("Sprint $ACTIVE_SPRINT marked complete but DoD validation FAILED")
    fi
fi

# Check 3: Sprint claims complete but retrospective missing
if [ -n "$ACTIVE_SPRINT" ]; then
    SPRINT_STATUS=$(jq -r ".sprints[\"$ACTIVE_SPRINT\"].status // empty" "$STATE_FILE" 2>/dev/null || echo "")
    RETRO_FILE="$ACTIVE_DIR/retrospective-sprint-$ACTIVE_SPRINT.md"
    
    if [ "$SPRINT_STATUS" = "complete" ] && [ ! -f "$RETRO_FILE" ]; then
        ISSUES+=("Sprint $ACTIVE_SPRINT closed but retrospective missing: $RETRO_FILE")
    fi
fi

# Check 4: HANDOFF.md not updated
HANDOFF_REQUIRED=$(jq -r ".sprints[\"$ACTIVE_SPRINT\"].requires_handoff_update // \"true\"" "$STATE_FILE" 2>/dev/null || echo "true")
if [ "$HANDOFF_REQUIRED" = "true" ]; then
    HANDOFF_UPDATED=$(jq -r ".sprints[\"$ACTIVE_SPRINT\"].handoff_updated // \"false\"" "$STATE_FILE" 2>/dev/null || echo "false")
    
    if [ "$HANDOFF_UPDATED" = "false" ] && [ -n "$ACTIVE_SPRINT" ]; then
        SPRINT_STATUS=$(jq -r ".sprints[\"$ACTIVE_SPRINT\"].status // empty" "$STATE_FILE" 2>/dev/null || echo "")
        if [ "$SPRINT_STATUS" = "complete" ]; then
            ISSUES+=("Sprint $ACTIVE_SPRINT closed but HANDOFF.md not updated")
        fi
    fi
fi

# If any issues found - BLOCK based on strictness
if [ ${#ISSUES[@]} -gt 0 ]; then
    
    # In permissive mode - only catastrophic state blocks
    if [ "$STRICTNESS" = "permissive" ]; then
        # Only block if state is catastrophic (corrupted state file, etc.)
        # For permissive, just warn and allow
        cat <<EOF >&2

⚠ Sprint state has inconsistencies (permissive mode allows continue):
EOF
        for issue in "${ISSUES[@]}"; do
            echo "  - $issue" >&2
        done
        echo "" >&2
        exit 0
    fi
    
    # In strict and lenient - BLOCK
    cat <<EOF >&2

╔════════════════════════════════════════════════════════════════╗
║          SPRINT VALIDATION GATE: BLOCKED                       ║
╠════════════════════════════════════════════════════════════════╣
║                                                                ║
║  Cannot finalize response - sprint state is inconsistent.      ║
║                                                                ║
║  Issues:                                                       ║
EOF
    for issue in "${ISSUES[@]}"; do
        echo "║    - $issue" | sed 's/$/                                                  /' | cut -c1-67 | sed 's/$/║/' >&2
    done
    cat <<EOF >&2
║                                                                ║
║  Resolution options:                                           ║
║    1. /sprint:complete - try to close sprint properly         ║
║    2. /sprint:cancel "<reason>" - cancel with retrospective   ║
║    3. Address the specific issues listed above                ║
║                                                                ║
║  Use /sprint:status to see current state.                     ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
EOF
    exit 1
fi

# All checks passed - allow stop
exit 0
