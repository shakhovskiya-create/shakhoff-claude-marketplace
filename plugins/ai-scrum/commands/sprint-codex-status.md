---
description: Diagnostic for external review pipeline. Reports Codex CLI availability, OpenRouter/DeepSeek fallback presence, last verdict source, geo-block detection.
argument-hint: ""
---

# /sprint:codex-status

Read-only. Useful before invoking external review.

## Checks

| Check | How |
|-------|-----|
| Codex CLI on PATH | `command -v codex` |
| Codex authenticated | `codex --version` exits 0 |
| OpenRouter key | env `OPENROUTER_API_KEY` set |
| DeepSeek model accessible | optional ping (skip if no key) |
| codex-plugin-cc installed | check `~/.claude/plugins/cache/codex` |
| Last review source | parse `.sprints/active/reviews/*.md` frontmatter `produced_by` |
| Geo-block heuristic | if Codex command fails with auth error pattern matching geoblock |

## Output

```
External Review Pipeline
========================

Codex CLI:           available (codex-cli 0.128.0)
codex-plugin-cc:     installed
OpenRouter fallback: configured (DeepSeek-V3)
Last verdict:        Codex (sprint-2, 2026-05-08)

Verdict: GREEN — primary path operational.
```

When primary unavailable but fallback present:

```
Codex CLI:           NOT FOUND on PATH
OpenRouter fallback: configured (DeepSeek-V3)

Verdict: YELLOW — primary unavailable; using fallback DeepSeek for external review.
```
