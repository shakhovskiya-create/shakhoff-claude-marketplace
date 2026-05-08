#!/usr/bin/env bash
# stop-validation-gate.sh
#
# Stop hook. HARD GATE — prevents agent from concluding while sprint state
# inconsistent. Reads JSON from stdin (ignored — uses on-disk state).

set -uo pipefail

# shellcheck source=_lib.sh
. "$(dirname "$0")/_lib.sh"

read_hook_input

ACTIVE_DIR=".sprints/active"
STATE_FILE="$ACTIVE_DIR/_state.json"

[ -f "$STATE_FILE" ] || exit 0

ACTIVE_SPRINT="$(jq -r '.active_sprint // empty' "$STATE_FILE" 2>/dev/null || echo "")"
PHASE="$(jq -r '.phase // empty' "$STATE_FILE" 2>/dev/null || echo "")"
TASK_CYCLE_STATUS="$(jq -r '.task_cycle_status // empty' "$STATE_FILE" 2>/dev/null || echo "")"

if [ "$TASK_CYCLE_STATUS" = "complete" ] || [ "$TASK_CYCLE_STATUS" = "cancelled" ]; then
    exit 0
fi

ISSUES=()
STRICTNESS="$(read_strictness)"

# Sprint not properly closed
if [ -n "$ACTIVE_SPRINT" ] && [ "$PHASE" = "execution" ]; then
    SPRINT_STATUS="$(jq -r --arg s "$ACTIVE_SPRINT" '.sprints[$s].status // empty' "$STATE_FILE" 2>/dev/null || echo "")"
    if [ "$SPRINT_STATUS" != "complete" ] && [ "$SPRINT_STATUS" != "cancelled" ]; then
        ISSUES+=("Sprint $ACTIVE_SPRINT in execution but not closed (use /sprint:complete or /sprint:cancel)")
    fi
fi

# Sprint complete but DoD failed
if [ -n "$ACTIVE_SPRINT" ]; then
    DOD_STATUS="$(jq -r --arg s "$ACTIVE_SPRINT" '.sprints[$s].dod_status // empty' "$STATE_FILE" 2>/dev/null || echo "")"
    SPRINT_STATUS="$(jq -r --arg s "$ACTIVE_SPRINT" '.sprints[$s].status // empty' "$STATE_FILE" 2>/dev/null || echo "")"
    if [ "$SPRINT_STATUS" = "complete" ] && [ "$DOD_STATUS" = "failed" ]; then
        ISSUES+=("Sprint $ACTIVE_SPRINT marked complete but DoD validation FAILED")
    fi
fi

# Sprint complete but retrospective missing
if [ -n "$ACTIVE_SPRINT" ]; then
    SPRINT_STATUS="$(jq -r --arg s "$ACTIVE_SPRINT" '.sprints[$s].status // empty' "$STATE_FILE" 2>/dev/null || echo "")"
    RETRO_FILE="$ACTIVE_DIR/retrospective-sprint-$ACTIVE_SPRINT.md"
    if [ "$SPRINT_STATUS" = "complete" ] && [ ! -f "$RETRO_FILE" ]; then
        ISSUES+=("Sprint $ACTIVE_SPRINT closed but retrospective missing: $RETRO_FILE")
    fi
fi

# HANDOFF.md not updated
if [ -n "$ACTIVE_SPRINT" ]; then
    HANDOFF_REQUIRED="$(jq -r --arg s "$ACTIVE_SPRINT" '.sprints[$s].requires_handoff_update // "true"' "$STATE_FILE" 2>/dev/null || echo "true")"
    HANDOFF_UPDATED="$(jq -r --arg s "$ACTIVE_SPRINT" '.sprints[$s].handoff_updated // "false"' "$STATE_FILE" 2>/dev/null || echo "false")"
    SPRINT_STATUS="$(jq -r --arg s "$ACTIVE_SPRINT" '.sprints[$s].status // empty' "$STATE_FILE" 2>/dev/null || echo "")"
    if [ "$HANDOFF_REQUIRED" = "true" ] && [ "$HANDOFF_UPDATED" = "false" ] && [ "$SPRINT_STATUS" = "complete" ]; then
        ISSUES+=("Sprint $ACTIVE_SPRINT closed but HANDOFF.md not updated")
    fi
fi

if [ ${#ISSUES[@]} -gt 0 ]; then
    if [ "$STRICTNESS" = "permissive" ]; then
        printf '\n⚠ Sprint state has inconsistencies (permissive mode allows continue):\n' >&2
        for issue in "${ISSUES[@]}"; do
            printf '  - %s\n' "$issue" >&2
        done
        echo "" >&2
        exit 0
    fi

    {
        printf '\n╔════════════════════════════════════════════════════════════════╗\n'
        printf   '║          SPRINT VALIDATION GATE: BLOCKED                       ║\n'
        printf   '╠════════════════════════════════════════════════════════════════╣\n'
        printf   '║ Cannot finalize response — sprint state is inconsistent.       ║\n'
        printf   '║ Issues:                                                        ║\n'
        for issue in "${ISSUES[@]}"; do
            printf '║   - %s\n' "$issue"
        done
        printf   '║ Resolution options:                                            ║\n'
        printf   '║   1. /sprint:complete — try to close sprint properly           ║\n'
        printf   '║   2. /sprint:cancel "<reason>" — cancel with retrospective     ║\n'
        printf   '║   3. Address the specific issues listed above                  ║\n'
        printf   '║ Use /sprint:status to see current state.                       ║\n'
        printf   '╚════════════════════════════════════════════════════════════════╝\n'
    } >&2
    exit 1
fi

exit 0
