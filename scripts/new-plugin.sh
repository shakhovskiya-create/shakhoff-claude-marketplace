#!/usr/bin/env bash
# new-plugin.sh <plugin-name> [--category=<cat>]
# Scaffolds plugins/<name>/ with valid manifests, hooks template, README, INSTALL,
# and registers it in .claude-plugin/marketplace.json.

set -euo pipefail

NAME="${1:-}"
[ -z "$NAME" ] && { echo "usage: $0 <plugin-name> [--category=<cat>]" >&2; exit 1; }

if [[ ! "$NAME" =~ ^[a-z][a-z0-9-]*$ ]]; then
    echo "ERROR: name must be kebab-case ([a-z][a-z0-9-]*)" >&2
    exit 1
fi

CATEGORY="utility"
shift || true
for arg in "$@"; do
    case "$arg" in
        --category=*) CATEGORY="${arg#--category=}" ;;
    esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PDIR="$ROOT/plugins/$NAME"
[ -d "$PDIR" ] && { echo "ERROR: $PDIR already exists" >&2; exit 1; }

mkdir -p "$PDIR/.claude-plugin" "$PDIR/commands" "$PDIR/skills" "$PDIR/agents" "$PDIR/hooks" "$PDIR/templates"

cat > "$PDIR/.claude-plugin/plugin.json" <<EOF
{
  "name": "$NAME",
  "version": "0.1.0",
  "description": "TODO: replace with one-paragraph description (>= 20 chars).",
  "author": { "name": "TODO", "email": "todo@example.com" },
  "license": "MIT",
  "keywords": [],
  "homepage": "https://github.com/shakhovskiya-create/shakhoff-claude-marketplace/tree/main/plugins/$NAME"
}
EOF

cat > "$PDIR/hooks/hooks.json" <<'EOF'
{
  "description": "TODO: describe hooks. Remove this file if plugin has no hooks.",
  "hooks": {}
}
EOF

cat > "$PDIR/README.md" <<EOF
# $NAME

TODO: что делает плагин.

## Команды

| Команда | Назначение |
|---------|------------|
|         |            |

## Установка

См. [INSTALL.md](INSTALL.md).
EOF

cat > "$PDIR/INSTALL.md" <<EOF
# $NAME — Installation

\`\`\`
/plugin marketplace add shakhovskiya-create/shakhoff-claude-marketplace
/plugin install $NAME@shakhoff-claude-marketplace
/reload-plugins
\`\`\`
EOF

cat > "$PDIR/commands/example.md" <<EOF
---
description: TODO: example command for $NAME.
argument-hint: ""
---

# /$NAME:example

TODO.
EOF

# Register in marketplace.json
MP="$ROOT/.claude-plugin/marketplace.json"
TMP="$(mktemp)"
jq --arg name "$NAME" --arg cat "$CATEGORY" --arg src "./plugins/$NAME" \
   '.plugins += [{
        name:$name,
        source:$src,
        description:"TODO: replace with one-paragraph description (>= 20 chars).",
        version:"0.1.0",
        category:$cat,
        homepage:("https://github.com/shakhovskiya-create/shakhoff-claude-marketplace/tree/main/plugins/" + $name),
        repository:"https://github.com/shakhovskiya-create/shakhoff-claude-marketplace",
        tags:[]
   }]' "$MP" > "$TMP" && mv "$TMP" "$MP"

echo "Created $PDIR/"
echo "Registered in $MP"
echo
echo "Next steps:"
echo "  1. Edit $PDIR/.claude-plugin/plugin.json (description, author)"
echo "  2. Edit $PDIR/README.md and INSTALL.md"
echo "  3. Add real commands/skills/agents"
echo "  4. ./scripts/validate-marketplace.sh"
