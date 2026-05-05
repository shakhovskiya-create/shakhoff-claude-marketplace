---
name: html-report-generator
description: "Generates self-contained HTML report from sprint cycle data. Picks up design system tokens from project's design system if detected (via design-system-detector). Self-contained file with inline CSS/JS, no CDN dependencies. Used at end of task cycle."
---

# HTML Report Generator

Генерирует красивый HTML отчёт из sprint cycle data.

## Когда применять

- Phase N+1 task cycle (final wrap-up)
- После всех retrospectives written
- Saved to `.sprints/archive/<TS>/report.html`

## Inputs

- Sprint cycle data:
  - Plan
  - All sprint files
  - All retrospectives
  - Reviews (SE + Codex)
  - HANDOFF update made
  - Task list with statuses
  
- Design system tokens (from design-system-detector skill)

## Workflow

### 1. Gather data

```python
data = {
    'task_name': sprint_cycle.task_name,
    'started': sprint_cycle.started_at,
    'completed': sprint_cycle.completed_at,
    'duration': calculate_duration(),
    'verdict': overall_verdict(),
    'sprints': [
        {
            'number': s.number,
            'name': s.name,
            'status': s.status,
            'goal': s.goal,
            'goal_achievement': s.goal_achievement,
            'estimated_min': s.estimated,
            'actual_min': s.actual,
            'tasks': [...],
            'increment': [...],
            'reviews': {...},
        }
        for s in sprints
    ],
    'task_list': [...],
    'findings': aggregate_findings(),  # if applicable
    'retrospective': task_cycle_retrospective,
    'handoff_update': handoff_update_content,
}
```

### 2. Detect design system

Через skill `design-system-detector`:
```python
design_tokens = design_system_detector.detect()
```

If found - use tokens.
If not - use baked-in neutral default.

### 3. Render template

Read `templates/html-report.template.html` и `templates/html-report-styles.template.css`.

Substitute placeholders:
- `{{TASK_NAME}}`
- `{{INLINE_STYLES}}` - CSS contents (with token overrides if design system found)
- `{{TIMELINE_ITEMS}}` - generated HTML for each sprint
- `{{SPRINTS_DETAIL}}` - per-sprint sections
- ...etc.

### 4. Self-contained generation

Принципы:
- ALL CSS inline в `<style>` block
- ALL JS inline (если any - prefer pure CSS animations)
- NO external links (CDN, Google Fonts)
- NO external resources

Charts/visualizations:
- SVG inline (не Chart.js, не D3 from CDN)
- Pure CSS bars и gradients где возможно
- Если нужен complex chart - generate SVG из data

Brand assets:
- If design system has logo - embed as base64 inline `<img>` или SVG
- If not - text-based brand placeholder

### 5. Generate sections

#### Header
- Brand area (design system logo или text)
- Task name
- Started/Completed timestamps
- Duration
- Overall verdict с color coding

#### Overview cards
- Sprint count + passed
- Tasks count + done  
- Time variance
- Findings count (если applicable)

Plus goal statement card.

#### Timeline visualization

Per sprint, horizontal bar:
```
Sprint 1: [████████░░░░░░] 18min (estimated 15min, +20%)
Sprint 2: [██████████░░░░] 24min (estimated 20min, +20%)
...
```

CSS + dynamic widths based on data.

#### Sprint details (collapsed by default)

`<details>` element per sprint:
- Click to expand
- Shows: tasks, increment, steps table, DoD checklist, reviews

#### Reviews section

- Internal SE: list of reviews per sprint
- External Codex: list или "not available"

#### Findings (if applicable)

For audit-type tasks - severity bar visualization:
```
[██ 2 BLOCKER ██████ 8 CRITICAL ████████████ 15 HIGH ████████████████ 16 MEDIUM ████ 5 LOW]
```

Plus collapsible findings list grouped by severity.

#### Retrospective

Two-column grid:
- Went well (left)
- Didn't go well (right)
- Lessons (full width below)
- Action items (full width)

#### HANDOFF section

Pre-formatted block showing what was added to HANDOFF.md.

### 6. Validate output

Before saving:
- Validate HTML well-formed
- Check no external links accidentally included
- Check file size reasonable (<500KB)

If validation fails - log error, fall back to simpler template.

### 7. Save

`.sprints/archive/<TS>/report.html`

Also generate `report.txt` simple text version для accessibility/email:

```
Sprint Cycle Report: {TASK_NAME}
================================
Started: {date}
Completed: {date}
Duration: {duration}

Sprints: 4 (all PASSED)
Tasks: 12 (10 done, 1 skipped, 1 failed)

[... text-based version of key sections ...]
```

## Design system integration details

### Token mapping

When design system detected с CSS variables:

```css
/* From project's DESIGN.master.md or design-system/ */
:root {
  --color-primary: #1a73e8;
  --color-secondary: #34a853;
  --font-heading: 'Inter';
  --space-md: 16px;
  /* etc. */
}
```

Generator extracts и applies:

```css
/* Generated report uses extracted tokens */
:root {
  /* Override defaults with project's tokens */
  --color-accent: #1a73e8; /* from design system */
  --font-sans: 'Inter', system-ui, sans-serif;
  /* etc. */
}
```

Default tokens still available для elements не covered by design system.

### Brand area

If design system has:
- Logo path (`logo.svg`, `logo.png`)
- Brand name
- Brand color

Use в header. If not - use plain text "Sprint Report" header.

### Typography

Design system fonts loaded inline (через base64 если font files small) или fallback to system fonts.

NO @font-face from external URLs (для self-contained requirement).

If design system uses webfonts:
- Inline base64 (works но bloats file)
- Or fallback к closest system font (cleaner)

Default fallback: -apple-system, BlinkMacSystemFont, 'Segoe UI', system-ui, sans-serif.

## Performance

Generation should complete in <30s даже for large cycles:
- Limit findings list to top 50 displayed (rest in collapsed раздел)
- Compress whitespace
- Minify embedded CSS

File size targets:
- Typical: 50-200 KB
- Maximum: 500 KB
- Above 500KB - warn, suggest excluding tool history

## Output

`.sprints/archive/<TS>/report.html` - main artifact
`.sprints/archive/<TS>/report.txt` - text fallback

Path returned to user в final summary message.

User opens HTML file in browser - works offline, portable, can email/share.

## Mobile / print

Template includes:
- Mobile responsive (single column on narrow screens)
- Print-friendly (`@media print` styles)
- Accessible (semantic HTML, ARIA labels где нужно)

## Limitations

- Pure HTML/CSS - no interactive features beyond `<details>` collapse
- No real-time updates (snapshot at generation time)
- Charts simple SVG, не interactive
- For complex interactive viz - users would need separate dashboard tool

That's acceptable - report is **summary artifact**, not live dashboard.
