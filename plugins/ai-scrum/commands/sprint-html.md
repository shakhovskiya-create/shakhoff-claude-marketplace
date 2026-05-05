---
description: "Regenerate HTML report for a sprint cycle (active or archived). Useful after design system changes or template updates."
argument-hint: "[--cycle=<archive-id>]"
---

# /sprint:html - Regenerate HTML report

Перегенерирует HTML отчёт для sprint cycle.

## Аргументы

- (no args): regenerate active cycle's report
- `--cycle=<archive-id>`: regenerate specific archived cycle's report

## Когда применять

- After design system changes (project's design system updated)
- After template updates в plugin
- After missed report generation
- Active sprint - regenerate work-in-progress preview

## Workflow

1. Locate cycle data:
   - Active: `.sprints/active/`
   - Archived: `.sprints/archive/<cycle-id>/`

2. Re-detect design system (skill `design-system-detector`)

3. Apply skill `html-report-generator`:
   - Read cycle data
   - Apply template + design tokens
   - Generate self-contained HTML

4. Save:
   - Active cycle: `.sprints/active/report.html` (preview, work in progress)
   - Archived: replace `.sprints/archive/<id>/report.html`

5. Output path к new report

## For active cycle

При regeneration during active cycle:
- Includes data only до current point
- Marks как "WORK IN PROGRESS - cycle not yet complete"
- Still useful как preview

После cycle completion - regenerate автоматически в финальной версии.

## For archived cycles

Useful если:
- Original generation failed
- Want updated styling после design system change
- Want different template version

## Output

```
HTML report regenerated:
  Path: .sprints/archive/2026-04-30-1432/report.html
  Size: 184 KB
  Design system: meridian-design-system (HIGH confidence)
  Template version: 0.1.0

Open в browser: file:///path/to/.sprints/archive/2026-04-30-1432/report.html
```
