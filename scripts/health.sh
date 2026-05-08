#!/usr/bin/env bash
# health.sh — emit JSON {plugins: {<name>: {version, manifest_valid, hooks_valid, ...}}}
# Used by README badge / CI dashboard.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

declare -a entries=()
overall_status="green"

for pdir in plugins/*/; do
    [ -d "$pdir" ] || continue
    name="$(basename "$pdir")"
    [ "$name" = "_shared" ] && continue

    manifest_valid=false
    hooks_valid=true
    version=""

    pmf="${pdir}.claude-plugin/plugin.json"
    if [ -f "$pmf" ] && jq empty "$pmf" >/dev/null 2>&1; then
        manifest_valid=true
        version="$(jq -r .version "$pmf")"
    fi

    hf="${pdir}hooks/hooks.json"
    if [ -f "$hf" ]; then
        jq -e '.hooks | type=="object"' "$hf" >/dev/null 2>&1 || hooks_valid=false
    fi

    cmd_count=$(find "${pdir}commands" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
    skill_count=$(find "${pdir}skills" -maxdepth 2 -name 'SKILL.md' 2>/dev/null | wc -l | tr -d ' ')
    agent_count=$(find "${pdir}agents" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')

    plugin_status="green"
    [ "$manifest_valid" = "false" ] && plugin_status="red"
    [ "$hooks_valid" = "false" ] && plugin_status="red"
    [ "$plugin_status" = "red" ] && overall_status="red"

    entries+=("$(jq -n \
        --arg name "$name" \
        --arg version "$version" \
        --argjson manifest_valid "$manifest_valid" \
        --argjson hooks_valid "$hooks_valid" \
        --argjson cmd_count "$cmd_count" \
        --argjson skill_count "$skill_count" \
        --argjson agent_count "$agent_count" \
        --arg status "$plugin_status" \
        '{($name): {version:$version, manifest_valid:$manifest_valid, hooks_valid:$hooks_valid, commands:$cmd_count, skills:$skill_count, agents:$agent_count, status:$status}}')")
done

merged="{}"
for e in "${entries[@]}"; do
    merged="$(jq -n --argjson a "$merged" --argjson b "$e" '$a * $b')"
done

ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
jq -n --arg ts "$ts" --arg overall "$overall_status" --argjson p "$merged" \
    '{generated_at:$ts, overall:$overall, plugins:$p}'
