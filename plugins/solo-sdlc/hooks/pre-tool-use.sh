#!/usr/bin/env bash
# PreToolUse hook - validates Bash commands before execution
# Blocks destructive operations even if Claude tries them.

set -e

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if [ -z "$COMMAND" ]; then
  exit 0
fi

# Patterns that should NEVER be allowed without explicit user confirmation
DANGEROUS_PATTERNS=(
  "rm -rf /"
  "rm -rf \$"
  "rm -rf ~"
  "rm -rf \\*"
  "git push --force"
  "git push -f"
  "git reset --hard origin"
  "DROP DATABASE"
  "DROP TABLE"
  "TRUNCATE"
  "dd if="
  "mkfs"
  "> /dev/sda"
  "chmod -R 777 /"
  ":(){ :|:& };:"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qiE "$pattern"; then
    echo "{\"decision\": \"block\", \"reason\": \"Blocked by safety hook: matches dangerous pattern '$pattern'. If you really need this, ask the user to run it manually.\"}"
    exit 0
  fi
done

# Warn (but allow) for slightly risky operations
WARN_PATTERNS=(
  "git push.*main"
  "git push.*master"
  "npm publish"
  "docker rmi"
)

for pattern in "${WARN_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qiE "$pattern"; then
    echo "{\"decision\": \"approve\", \"reason\": \"Warning: '$pattern' is risky. Make sure you have user confirmation.\"}"
    exit 0
  fi
done

exit 0
