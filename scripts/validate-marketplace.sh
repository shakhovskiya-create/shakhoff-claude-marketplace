#!/usr/bin/env bash
# validate-marketplace.sh
#
# Self-validation for the marketplace and its plugins.
# Checks:
#   1. .claude-plugin/marketplace.json valid (schema)
#   2. Each plugins/<name>/.claude-plugin/plugin.json valid (schema)
#   3. Each plugins/<name>/hooks/hooks.json valid (schema)
#   4. Version sync (marketplace.json plugin entry == plugin.json)
#   5. Required frontmatter present in commands/skills/agents
#   6. README/INSTALL exist per plugin
#
# Schemas: schemas/*.schema.json
# Tools required: jq. ajv (npx) is optional and used when available for full
#                 schema validation; otherwise we do shape-checks via jq.
#
# Exit code: 0 on green, 1 if any check fails.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

GREEN="\033[32m"; RED="\033[31m"; YELLOW="\033[33m"; RESET="\033[0m"
fail_count=0
warn_count=0
ok_count=0

ok()   { printf "${GREEN}OK${RESET}    %s\n" "$1"; ok_count=$((ok_count+1)); }
warn() { printf "${YELLOW}WARN${RESET}  %s\n" "$1"; warn_count=$((warn_count+1)); }
fail() { printf "${RED}FAIL${RESET}  %s\n" "$1"; fail_count=$((fail_count+1)); }

require() { command -v "$1" >/dev/null 2>&1 || { fail "missing tool: $1"; exit 1; }; }
require jq

HAS_AJV=0
if command -v ajv >/dev/null 2>&1; then HAS_AJV=1
elif command -v npx >/dev/null 2>&1 && npx --no-install ajv --version >/dev/null 2>&1; then
    HAS_AJV=1
    ajv() { npx --no-install ajv "$@"; }
fi

fm_block() {
    # Print lines between first and second '---' frontmatter markers.
    awk '/^---$/{c++;next} c==1' "$1"
}

ajv_validate() {
    local schema="$1" data="$2"
    if [ "$HAS_AJV" = "1" ]; then
        if ajv validate -s "$schema" -d "$data" --strict=false >/dev/null 2>&1; then
            return 0
        fi
        ajv validate -s "$schema" -d "$data" --strict=false 2>&1 | head -3
        return 1
    fi
    # Fallback: just JSON parse
    jq empty "$data" 2>&1 | head -1 && return 0 || return 1
}

# 1. marketplace.json
MP=".claude-plugin/marketplace.json"
if [ ! -f "$MP" ]; then
    fail "$MP missing"
else
    if jq empty "$MP" >/dev/null 2>&1; then ok "$MP json valid"; else fail "$MP json invalid"; fi
    if ajv_validate "schemas/marketplace.schema.json" "$MP"; then ok "$MP schema-valid"; else fail "$MP schema invalid"; fi
fi

# 2-4. per-plugin checks
for pdir in plugins/*/; do
    [ -d "$pdir" ] || continue
    pname="$(basename "$pdir")"
    [ "$pname" = "_shared" ] && continue

    pmf="${pdir}.claude-plugin/plugin.json"
    if [ ! -f "$pmf" ]; then fail "$pname: plugin.json missing"; continue; fi
    if ! jq empty "$pmf" >/dev/null 2>&1; then fail "$pname: plugin.json invalid json"; continue; fi
    if ajv_validate "schemas/plugin.schema.json" "$pmf"; then ok "$pname/plugin.json"; else fail "$pname/plugin.json schema"; fi

    # version sync
    pjver="$(jq -r .version "$pmf")"
    mpver="$(jq -r --arg n "$pname" '.plugins[] | select(.name==$n) | .version' "$MP")"
    if [ -z "$mpver" ]; then
        fail "$pname not registered in $MP"
    elif [ "$pjver" != "$mpver" ]; then
        fail "$pname version mismatch: plugin.json=$pjver, marketplace.json=$mpver"
    else
        ok "$pname version synced ($pjver)"
    fi

    # hooks
    hf="${pdir}hooks/hooks.json"
    if [ -f "$hf" ]; then
        if ! jq empty "$hf" >/dev/null 2>&1; then
            fail "$pname/hooks.json invalid json"
        else
            top_keys="$(jq -r '.hooks | keys_unsorted | join(",")' "$hf" 2>/dev/null || echo "")"
            case "$top_keys" in
                *PreToolUse*|*PostToolUse*|*Stop*|*SessionStart*|*UserPromptSubmit*|*Notification*|*PreCompact*|*SubagentStop*)
                    ok "$pname/hooks.json shape" ;;
                "")
                    fail "$pname/hooks.json: top-level .hooks not an object" ;;
                *)
                    fail "$pname/hooks.json: unknown event keys ($top_keys)" ;;
            esac
            if ajv_validate "schemas/plugin-hooks.schema.json" "$hf"; then ok "$pname/hooks.json schema"; else fail "$pname/hooks.json schema"; fi
        fi
        # All shell hooks executable & syntactically valid
        for sh in "${pdir}hooks/"*.sh; do
            [ -f "$sh" ] || continue
            [ -x "$sh" ] || warn "$sh not executable (chmod +x)"
            if bash -n "$sh" 2>/dev/null; then
                ok "$sh bash -n"
            else
                fail "$sh syntax"
            fi
        done
    fi

    # README/INSTALL
    [ -f "${pdir}README.md" ]  || fail "$pname missing README.md"
    [ -f "${pdir}INSTALL.md" ] || warn "$pname missing INSTALL.md (recommended)"

    # Frontmatter checks. Use fm_block (hoisted to top) to avoid
    # SIGPIPE quirks under `set -o pipefail` when grep -q short-circuits.
    # Use bash regex (not piped grep) to avoid SIGPIPE under pipefail.
    has_field() { [[ $'\n'"$1"$'\n' =~ $'\n'"$2":[[:space:]] ]]; }

    for cmd in "${pdir}commands/"*.md; do
        [ -f "$cmd" ] || continue
        first="$(head -1 "$cmd")"
        [ "$first" = "---" ] || { fail "$cmd: no frontmatter"; continue; }
        block="$(fm_block "$cmd")"
        has_field "$block" "description" || fail "$cmd: missing description"
    done
    for skl in "${pdir}skills/"*/SKILL.md; do
        [ -f "$skl" ] || continue
        first="$(head -1 "$skl")"
        [ "$first" = "---" ] || { fail "$skl: no frontmatter"; continue; }
        block="$(fm_block "$skl")"
        has_field "$block" "name" || fail "$skl: missing name"
        has_field "$block" "description" || fail "$skl: missing description"
    done
    for ag in "${pdir}agents/"*.md; do
        [ -f "$ag" ] || continue
        first="$(head -1 "$ag")"
        [ "$first" = "---" ] || { fail "$ag: no frontmatter"; continue; }
        block="$(fm_block "$ag")"
        for k in name description tools; do
            has_field "$block" "$k" || fail "$ag: missing $k"
        done
    done
done

printf "\nSummary: %d ok, %d warn, %d fail\n" "$ok_count" "$warn_count" "$fail_count"
[ "$fail_count" -eq 0 ] || exit 1
exit 0
