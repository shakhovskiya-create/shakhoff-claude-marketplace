#!/usr/bin/env bash
# PreToolUse hook (Bash). Blocks destructive commands.
# Reads JSON from stdin (Claude Code hook contract).

set -euo pipefail

INPUT="$(cat)"
COMMAND="$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null || echo "")"

if [ -z "$COMMAND" ]; then
  exit 0
fi

# Fixed-string patterns (matched via grep -F). One per substring; substring match.
# Each must be a literal substring of $COMMAND that we want to BLOCK.
DANGEROUS_FIXED=(
  "rm -rf /"
  "rm -rf ~"
  "rm -rf \$HOME"
  "rm -rf /*"
  "git push --force"
  "git push -f "
  "git push --force-with-lease"
  "git reset --hard origin"
  "DROP DATABASE"
  "DROP TABLE"
  "TRUNCATE"
  "dd if="
  "mkfs"
  "> /dev/sda"
  ">/dev/sda"
  "chmod -R 777 /"
  ":(){ :|:& };:"
  "curl | sh"
  "curl | bash"
  "wget -O- | sh"
)

for pattern in "${DANGEROUS_FIXED[@]}"; do
  if printf '%s' "$COMMAND" | grep -qiF -- "$pattern"; then
    jq -n --arg p "$pattern" '{decision:"block", reason:("Blocked by safety hook: matches dangerous pattern \"" + $p + "\". If you really need this, ask the user to run it manually.")}'
    exit 0
  fi
done

# Regex-anchored extra patterns (variable-rich).
# Each must be a valid grep -E regex.
DANGEROUS_REGEX=(
  '\brm[[:space:]]+-rf[[:space:]]+\$[A-Za-z_]'
  '\bsudo[[:space:]]+rm[[:space:]]+-rf'
)

for re in "${DANGEROUS_REGEX[@]}"; do
  if printf '%s' "$COMMAND" | grep -qiE -- "$re"; then
    jq -n --arg r "$re" '{decision:"block", reason:("Blocked by safety hook: matches risky regex /" + $r + "/.")}'
    exit 0
  fi
done

# Risky-but-allowed: emit informational note (does not block).
WARN_FIXED=(
  "git push origin main"
  "git push origin master"
  "npm publish"
  "docker rmi"
)
for pattern in "${WARN_FIXED[@]}"; do
  if printf '%s' "$COMMAND" | grep -qiF -- "$pattern"; then
    jq -n --arg p "$pattern" '{decision:"approve", reason:("Heads-up: \"" + $p + "\" is risky. Confirm with user.")}'
    exit 0
  fi
done

exit 0
