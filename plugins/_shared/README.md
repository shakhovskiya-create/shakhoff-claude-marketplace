# `_shared` — common knowledge across plugins

This directory holds documentation that multiple plugins reference, kept here
to avoid drift. Plugins do NOT install from here; they reference paths via
their own SKILL.md.

## Files

- `tdd-discipline.md` — canonical TDD rubric (consumed by `solo-sdlc:tdd`,
  `ai-scrum:test-first-enforcer`).
- `code-review-rubric.md` — multi-perspective review checklist (consumed by
  `solo-sdlc:code-review`, `ai-scrum:senior-engineer-reviewer`).
- `verification-rubric.md` — verification categories and evidence types
  (consumed by `solo-sdlc:verify`, `ai-scrum:dod-validator`).

## Why

Two plugins encoding "TDD discipline" diverge silently. Centralizing the
rubric here makes drift visible: a plugin must update its skill to point at
the same `_shared` file, OR document why it diverges.

## Non-binding

`_shared` is reference, not runtime. Plugin authors copy/inline as preferred,
but commit messages noting deviation are expected.
