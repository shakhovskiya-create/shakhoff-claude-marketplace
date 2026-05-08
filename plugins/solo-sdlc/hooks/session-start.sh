#!/usr/bin/env bash
# SessionStart hook. Injects context about features in progress.
# Output: JSON {"additional_context": "..."} via stdout.

set -euo pipefail

WORKSPACE="$(pwd)"

IN_PROGRESS=""
if [ -d "$WORKSPACE/docs/specs" ]; then
  for dir in "$WORKSPACE/docs/specs"/*/; do
    [ -d "$dir" ] || continue
    feature="$(basename "$dir")"
    if [ -f "$dir/brief.md" ] && [ ! -f "$dir/prd.md" ]; then
      IN_PROGRESS="${IN_PROGRESS}"$'\n'"- [${feature}] Phase 1 (Discovery), brief written"
    elif [ -f "$dir/prd.md" ] && [ ! -f "$WORKSPACE/docs/architecture/$feature/design.md" ]; then
      IN_PROGRESS="${IN_PROGRESS}"$'\n'"- [${feature}] Phase 2 (Requirements), PRD written"
    fi
  done
fi

CONTEXT="Session started in ${WORKSPACE}."$'\n\n'"Features in progress:${IN_PROGRESS}"$'\n\n'"Remember: Plan first, verify always, recommend after every phase. Read .claude/CLAUDE.md if you haven't already this session."

if command -v jq >/dev/null 2>&1; then
    jq -n --arg ctx "$CONTEXT" '{additional_context: $ctx}'
else
    # jq absent — fall back to python3 for safe JSON encoding.
    if command -v python3 >/dev/null 2>&1; then
        python3 -c 'import json,sys; print(json.dumps({"additional_context": sys.argv[1]}))' "$CONTEXT"
    else
        # Last-resort: best-effort encode; may break with quotes.
        printf '{"additional_context": %q}\n' "$CONTEXT"
    fi
fi

exit 0
