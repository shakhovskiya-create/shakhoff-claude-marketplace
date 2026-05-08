#!/usr/bin/env bash
# Shared helpers for ai-scrum hooks.
# Sourced by every hook script.
#
# Provides:
#   read_hook_input        — slurps stdin JSON into HOOK_INPUT
#   hook_field <jq-expr>   — extracts field from HOOK_INPUT (silent on parse error)
#   to_epoch <ISO8601>     — portable ISO8601→epoch (GNU date or BSD date or python3)
#   read_strictness        — reads strictness from .sprints/config.yaml (default strict)

# shellcheck disable=SC2034
set -uo pipefail

HOOK_INPUT=""

read_hook_input() {
    if [ -t 0 ]; then
        HOOK_INPUT="{}"
    else
        HOOK_INPUT="$(cat)"
        [ -z "$HOOK_INPUT" ] && HOOK_INPUT="{}"
    fi
}

hook_field() {
    local expr="$1"
    if ! command -v jq >/dev/null 2>&1; then
        echo ""
        return 0
    fi
    printf '%s' "$HOOK_INPUT" | jq -r "$expr // empty" 2>/dev/null || echo ""
}

to_epoch() {
    local ts="$1"
    [ -z "$ts" ] && { echo 0; return; }
    if date -d "$ts" +%s >/dev/null 2>&1; then
        date -d "$ts" +%s
    elif date -j -f "%Y-%m-%dT%H:%M:%SZ" "$ts" +%s >/dev/null 2>&1; then
        date -j -f "%Y-%m-%dT%H:%M:%SZ" "$ts" +%s
    elif command -v python3 >/dev/null 2>&1; then
        python3 -c "import sys,datetime; s=sys.argv[1].rstrip('Z'); print(int(datetime.datetime.fromisoformat(s).replace(tzinfo=datetime.timezone.utc).timestamp()))" "$ts" 2>/dev/null || echo 0
    else
        echo 0
    fi
}

read_strictness() {
    local cfg=".sprints/config.yaml"
    local s="strict"
    if [ -f "$cfg" ]; then
        s="$(grep -E "^strictness:" "$cfg" 2>/dev/null | awk '{print $2}' | head -1)"
        [ -z "$s" ] && s="strict"
    fi
    echo "$s"
}

read_grace_minutes() {
    local cfg=".sprints/config.yaml"
    local g=5
    if [ -f "$cfg" ]; then
        local v
        v="$(grep -E "checkin_warning_after_minutes:" "$cfg" 2>/dev/null | awk '{print $2}' | head -1)"
        [[ "$v" =~ ^[0-9]+$ ]] && g="$v"
    fi
    echo "$g"
}
