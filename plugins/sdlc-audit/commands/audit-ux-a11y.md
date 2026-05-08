---
description: UX + accessibility audit. WCAG 2.2 AA checks via axe-core when frontend present, plus heuristics on keyboard flow, contrast, focus management, semantic HTML. Static + optional headless browser.
argument-hint: "[--scope=<path>] [--standard=AA|AAA] [--screenshots]"
---

# /audit:ux-a11y

Запускает agent `ux-a11y-auditor` со skill `ux-a11y-audit`.

## Phases

1. **Static**
   - Missing alt text, missing labels, role mismatch.
   - Color contrast (parse Tailwind/CSS, compare to WCAG ratio).
   - Focus order via tab-index audit.
   - Form-association issues.

2. **Dynamic (depth=standard+)**
   - Run axe-core (`npx @axe-core/cli`) on each route returned by `/audit:architecture` route map.
   - Capture violations → finding format.

3. **Heuristics**
   - Modal traps (focus restore on close).
   - Skip-links present.
   - Semantic landmark roles (`<main>`, `<nav>`).
   - Empty buttons, links without text.

4. **Screenshots** (optional)
   - With `--screenshots`, capture each route at default + dark mode + 200% zoom for the report.

## Output

Findings tagged `phase: "ux_a11y"`. Each includes WCAG criterion id + recommended fix snippet.

## Pre-req

Detect frontend via `language-detector` skill. Skip с INFO finding если фронтенда нет.
