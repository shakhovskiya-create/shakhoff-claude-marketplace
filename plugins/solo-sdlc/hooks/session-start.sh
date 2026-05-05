#!/usr/bin/env bash
# SessionStart hook - prepares the session
# Loads recent decisions, checks setup health.

set -e

WORKSPACE=$(pwd)

# Check if docs/specs has anything in progress
IN_PROGRESS=""
if [ -d "$WORKSPACE/docs/specs" ]; then
  for dir in "$WORKSPACE/docs/specs"/*/; do
    if [ -d "$dir" ]; then
      feature=$(basename "$dir")
      # Check if there's a brief but no PRD - means in Phase 1
      if [ -f "$dir/brief.md" ] && [ ! -f "$dir/prd.md" ]; then
        IN_PROGRESS="$IN_PROGRESS\n- [$feature] in Phase 1 (Discovery), brief written"
      elif [ -f "$dir/prd.md" ] && [ ! -f "$WORKSPACE/docs/architecture/$feature/design.md" ]; then
        IN_PROGRESS="$IN_PROGRESS\n- [$feature] in Phase 2 (Requirements), PRD written"
      fi
    fi
  done
fi

# Output context to inject
cat <<EOF
{
  "additional_context": "Session started in $WORKSPACE.\n\nFeatures in progress:$IN_PROGRESS\n\nRemember: Plan first, verify always, recommend after every phase. Read .claude/CLAUDE.md if you haven't already this session."
}
EOF

exit 0
