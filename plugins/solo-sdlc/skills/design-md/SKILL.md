---
name: design-md
description: Maintain a DESIGN.md file (Google Labs format) describing the project's visual identity for coding agents. Use this skill whenever a project has a design system, when extracting tokens from a mockup, when frontend agents need to know design tokens, or when working with shared component libraries. The DESIGN.md is the persistent source of truth that survives across sessions and binds frontend agents to consistent visual choices.
---

# DESIGN.md Skill

## Why This Matters

Without a DESIGN.md, frontend agents reinvent design choices on every task: maybe Tailwind defaults, maybe shadcn defaults, maybe whatever they last saw. Result: dashboard #4 looks subtly different from dashboard #3.

DESIGN.md is the canonical source of truth for visual identity. It's:
- **Machine-readable** (YAML frontmatter with tokens)
- **Human-readable** (markdown body with rationale)
- **Validated** (Google's CLI lints broken refs, WCAG contrast)
- **Exportable** (Tailwind config, DTCG tokens)
- **Persistent** (lives in repo, version-controlled)

This skill complements `mock-fidelity`: when extracting tokens from a mockup, save them to DESIGN.md instead of just `tokens.css`. Frontend agents (`frontend-react`, `frontend-vue`, `mock-implementer`) then read DESIGN.md as their visual contract.

## When to Trigger

ALWAYS use this skill when:
- Project has more than one frontend page/component (you need a design system)
- User provides a mockup and you're extracting tokens (save in DESIGN.md format)
- User mentions design tokens, design system, brand guidelines, visual identity
- Onboarding to a project that already has a design system but no DESIGN.md
- Refactoring scattered hardcoded design values

Skip for:
- Throwaway prototypes
- Single-page tools where visual consistency doesn't matter

## Pre-flight: Install the CLI

The Google Labs CLI validates DESIGN.md and exports to other formats:

```bash
npm install -g @google/design.md
# or use npx without installing:
npx @google/design.md lint DESIGN.md
```

If the CLI is not installed, the skill still works - validation just won't be automated.

## Workflow

### Step 1: Determine entry point

**A. Bootstrapping a new project:**
- User has a mockup → extract tokens via `mock-fidelity`, output to DESIGN.md
- User has Figma → use Figma MCP if available, output to DESIGN.md
- Empty slate → propose a starting palette + typography, output to DESIGN.md, refine with user

**B. Joining a project with scattered tokens:**
- Search for hardcoded colors/sizes in the codebase
- Audit for repetition (same #1A1C1E used in 12 files = a token)
- Consolidate into DESIGN.md
- Replace hardcoded values with token references

**C. Updating an existing DESIGN.md:**
- Run `lint` first
- Apply changes
- Run `diff` against previous version
- Re-run `lint`

### Step 2: Write DESIGN.md

Save to `DESIGN.md` at project root (or `docs/design/DESIGN.md` for monorepos).

Template:

```markdown
---
version: alpha
name: <project name>
description: <one-line description of the visual identity>

colors:
  primary: "#1A1C1E"
  on-primary: "#FFFFFF"
  secondary: "#6C7278"
  on-secondary: "#FFFFFF"
  tertiary: "#B8422E"
  on-tertiary: "#FFFFFF"
  neutral: "#F7F5F2"
  on-neutral: "#1A1C1E"
  surface: "#FFFFFF"
  on-surface: "#1A1C1E"
  border: "#E5E7EB"
  success: "#10B981"
  warning: "#F59E0B"
  error: "#EF4444"
  info: "#3B82F6"

typography:
  display:
    fontFamily: Inter
    fontSize: 3rem
    fontWeight: 700
    lineHeight: 1.1
    letterSpacing: -0.02em
  h1:
    fontFamily: Inter
    fontSize: 2.25rem
    fontWeight: 700
    lineHeight: 1.2
  h2:
    fontFamily: Inter
    fontSize: 1.875rem
    fontWeight: 600
    lineHeight: 1.25
  h3:
    fontFamily: Inter
    fontSize: 1.5rem
    fontWeight: 600
    lineHeight: 1.3
  body-lg:
    fontFamily: Inter
    fontSize: 1.125rem
    lineHeight: 1.5
  body-md:
    fontFamily: Inter
    fontSize: 1rem
    lineHeight: 1.5
  body-sm:
    fontFamily: Inter
    fontSize: 0.875rem
    lineHeight: 1.4
  label:
    fontFamily: Inter
    fontSize: 0.875rem
    fontWeight: 500
    lineHeight: 1
  caption:
    fontFamily: Inter
    fontSize: 0.75rem
    lineHeight: 1.3

spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  "2xl": 48px
  "3xl": 64px

rounded:
  sm: 4px
  md: 8px
  lg: 12px
  xl: 16px
  full: 9999px

components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.md}"
    typography: "{typography.label}"
    padding: 12px 16px
  button-primary-hover:
    backgroundColor: "{colors.tertiary}"
    textColor: "{colors.on-tertiary}"
  button-secondary:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.primary}"
    rounded: "{rounded.md}"
    padding: 12px 16px
  card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    padding: 24px
  input:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.md}"
    padding: 8px 12px
    height: 40px
---

## Overview

<2-3 sentences describing the visual character. Examples:
- "Architectural Minimalism meets Journalistic Gravitas"
- "Industrial precision with warm metal accents"
- "Soft Scandinavian neutrals; airy and uncluttered">

## Colors

The palette is rooted in <description of the foundation>.

- **Primary ({colors.primary}):** <where this is used>
- **Secondary ({colors.secondary}):** <where this is used>
- **Tertiary ({colors.tertiary}):** <reserved for what>
- **Neutral ({colors.neutral}):** <surfaces, backgrounds>

## Typography

<choice of typeface and why>. The hierarchy is:
- **Display** for hero sections
- **H1-H3** for section headings
- **Body-lg / md / sm** for prose
- **Label** for buttons, form labels, navigation
- **Caption** for metadata, timestamps

## Layout

<grid system, max-widths, breakpoints>

## Components

<rationale for component choices, when to use which variant>

## Do's and Don'ts

**Do:**
- Use {colors.tertiary} only for primary calls-to-action
- Maintain 4.5:1 contrast on all text
- Use spacing tokens (no arbitrary px values)

**Don't:**
- Mix multiple accent colors in one view
- Use shadows for hierarchy (use weight/size instead)
- Hardcode font sizes outside the typography scale
```

### Step 3: Validate with the CLI

```bash
npx @google/design.md lint DESIGN.md
```

The linter checks:
- **broken-ref** (error): token references that don't resolve
- **missing-primary** (warning): no primary color defined
- **contrast-ratio** (warning): button text/bg below WCAG AA (4.5:1)
- **orphaned-tokens** (warning): colors defined but never used
- **token-summary** (info): summary of token counts
- **missing-sections** (info): optional sections absent
- **missing-typography** (warning): colors but no typography
- **section-order** (warning): sections out of canonical order

Fix all errors. Address warnings (or document why they're acceptable in the prose).

### Step 4: Export to your framework

#### For Tailwind projects

```bash
npx @google/design.md export --format tailwind DESIGN.md > tailwind.theme.json
```

Then import in `tailwind.config.js`:
```javascript
import theme from './tailwind.theme.json' with { type: 'json' };

export default {
  theme: {
    extend: theme,
  },
  // ...
};
```

#### For projects using DTCG (Style Dictionary, etc.)

```bash
npx @google/design.md export --format dtcg DESIGN.md > tokens.json
```

#### For raw CSS variables

The Google CLI doesn't have a CSS export yet. Workaround: read DESIGN.md, generate CSS variables manually:

```css
/* Generated from DESIGN.md - do not edit by hand */
:root {
  --color-primary: #1A1C1E;
  --color-on-primary: #FFFFFF;
  /* ... */
}
```

### Step 5: Wire it into agents

Add to `.claude/CLAUDE.md` (or update if section exists):

```markdown
## Design System

Visual identity is defined in `DESIGN.md` (Google Labs format) at the project root.

When implementing UI:
1. Read `DESIGN.md` first
2. Use ONLY tokens defined there - never hardcode design values
3. If a needed token doesn't exist, propose adding it to DESIGN.md before using it
4. Run `npx @google/design.md lint DESIGN.md` after any change
5. Re-export tokens to Tailwind/CSS after any DESIGN.md change

The frontend agents (`frontend-react`, `frontend-vue`, `mock-implementer`) MUST consult `DESIGN.md` before generating any UI code.
```

### Step 6: Establish the update workflow

When the design changes:

1. Edit DESIGN.md
2. Run `lint` - fix errors
3. Run `diff` against previous version:
   ```bash
   npx @google/design.md diff DESIGN.md.before DESIGN.md
   ```
4. Re-export tokens
5. If changes are breaking (removed tokens, renamed): grep codebase for usage, update or migrate
6. Commit DESIGN.md and exports together

## Integration with `mock-fidelity` skill

When the user provides a mockup:

1. `mock-fidelity` extracts visual tokens (colors, typography, spacing, etc.)
2. `mock-fidelity` saves them to DESIGN.md (this skill's format)
3. `mock-fidelity` runs `npx @google/design.md lint DESIGN.md` to validate
4. `mock-fidelity` exports to Tailwind config
5. `mock-fidelity` builds components using tokens, NOT hardcoded values
6. Side-by-side verification proceeds as before

The DESIGN.md is the durable artifact. The CSS/Tailwind exports are derived.

## Integration with frontend agents

`frontend-react`, `frontend-vue`, `mock-implementer` should:
1. Read `DESIGN.md` at start of any UI task
2. Reference tokens by name (`{colors.primary}`) not value (`#1A1C1E`)
3. Use Tailwind classes that map to tokens (`bg-primary`, `text-on-primary`)
4. NEVER hardcode colors/spacing/typography in components

## Multi-product Architecture (master + product overrides)

For organizations with multiple products sharing brand identity, use this pattern:

```
ekf-design-system/                  ← shared design package (separate repo or monorepo dir)
├── DESIGN.master.md                ← corporate master with brand-level tokens
├── compile.mjs                     ← merger script
└── package.json

products/
├── psa/
│   ├── DESIGN.product.md           ← product overrides (extends master)
│   └── src/styles/                 ← compiled output (gitignored)
└── ...
```

**Master DESIGN.md** contains:
- Brand colors (corporate red/yellow/etc - never overridden)
- Brand typography (corporate font stack)
- Universal spacing/radii/shadow scales
- Semantic colors (success/warning/error/info)
- Theme variants (light/dark/high-contrast)
- Motion presets
- Iconography rules
- Voice/content guidelines

**Product DESIGN.product.md** contains ONLY overrides:
```yaml
---
extends: ../design-system/DESIGN.master.md
extends-version: ">=1.0.0 <2.0.0"
version: "1.0.0"
name: PSA - Project Sales Analytics

colors:
  primary: "{colors.gray-900}"   # override: black instead of brand-red
  on-primary: "#FFFFFF"

components:
  metric-card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.btn}"
    padding: 20px
---
```

A reference implementation lives at `examples/design-system/` in this kit:
- `DESIGN.master.md` - EKF Master (extracted from IMPACT)
- `compile.mjs` - merger with Google CLI integration
- `products/DESIGN.{impact,psa,crm}.md` - three example overrides
- `ci-templates/` - GitHub Actions for drift detection and master propagation

To use it: copy `examples/design-system/` into a separate shared repo (`ekf-design-system`), then add as git submodule to each product. Each product writes its own `DESIGN.product.md` and runs `compile.mjs` via npm script.

## Closing Google CLI gaps

The Google CLI (alpha) doesn't natively support: motion/transitions, themes (light/dark), iconography spec, illustration policies, brand rules. These are added as extension sections in the YAML and exported via custom exporters in `compile.mjs`.

### Gap 1: Motion / animations

Add to YAML:
```yaml
motion:
  duration:
    instant: 0ms
    fast: 120ms
    base: 200ms
    slow: 320ms
  easing:
    standard: "cubic-bezier(0.2, 0.8, 0.2, 1)"
    fallback: "ease"
  reduced-motion:
    duration-multiplier: 0
  presets:
    fade-in:
      properties: opacity
      duration: "{motion.duration.base}"
      easing: "{motion.easing.standard}"
      from: { opacity: 0 }
      to: { opacity: 1 }
    pulse:
      duration: 1400ms
      easing: "{motion.easing.standard}"
      iteration: infinite
      keyframes:
        "0%": { transform: "scale(1)", opacity: 1 }
        "50%": { transform: "scale(1.4)", opacity: 0.5 }
        "100%": { transform: "scale(1)", opacity: 1 }
```

Custom exporter generates `motion.css`:
```css
:root {
  --duration-fast: 120ms;
  --easing-standard: cubic-bezier(0.2, 0.8, 0.2, 1);
}

@keyframes fade-in {
  from { opacity: 0 }
  to { opacity: 1 }
}
.animate-fade-in { animation: fade-in 200ms cubic-bezier(0.2, 0.8, 0.2, 1) 1; }

@media (prefers-reduced-motion: reduce) {
  * { animation-duration: 0ms !important; transition-duration: 0ms !important; }
}
```

### Gap 2: Themes (light/dark/high-contrast)

Add to YAML:
```yaml
themes:
  light:
    colors:
      surface: "#FFFFFF"
      on-surface: "{colors.gray-900}"
      border: "{colors.gray-200}"
  dark:
    colors:
      surface: "{colors.gray-800}"
      on-surface: "#FFFFFF"
      border: "{colors.gray-700}"
  high-contrast:
    colors:
      surface: "#FFFFFF"
      on-surface: "#000000"
      border: "#000000"
```

Brand colors stay constant (`ekf-red` is `ekf-red` in any theme). Only semantic tokens (`surface`, `on-surface`, `border`) switch per theme.

Custom exporter generates `tokens-dark.css`:
```css
[data-theme="dark"] {
  --color-surface: #1F2937;
  --color-on-surface: #FFFFFF;
  --color-border: #374151;
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    /* dark overrides */
  }
}
```

Usage in app: `<html data-theme="dark">` or omit attribute for auto.

### Gap 3: Iconography

Add to YAML:
```yaml
iconography:
  library: lucide-react
  default-stroke-width: 2
  default-stroke: currentColor
  default-fill: none
  default-linecap: round
  default-linejoin: round
  sizes:
    sm: 16
    md: 20
    lg: 22
    xl: 24
  semantic-colors:
    icon-primary: "{colors.on-surface}"
    icon-success: "{colors.success}"
    icon-error: "{colors.error}"
  custom-icons-path: src/assets/icons/
  rules:
    - "Use lucide-react for standard icons"
    - "Custom icons go in src/assets/icons/ as SVG with stroke=currentColor"
    - "Never use emoji as functional icons"
    - "All icons must have aria-label or aria-hidden=true"
```

Custom exporter generates `iconography.json` for tooling consumption.

### Gap 4: Illustrations

For data-product apps (like EKF), the illustration policy might simply be "none":
```yaml
illustrations:
  policy: none
  rationale: "Clinical data dashboards. No photography, no illustrations, no patterns."
```

For products that DO use illustrations:
```yaml
illustrations:
  source: figma
  source-url: https://figma.com/file/...
  format: SVG
  storage: src/assets/illustrations/
  conventions:
    style: stroke-only
    max-colors: 3
    palette-source: brand-tokens-only
    line-weight: 2px
  optimization:
    tool: svgo
  rules:
    - "Export from Figma at 1x; optimize via svgo"
    - "Colors must reference brand palette"
    - "Stroke uses currentColor where possible"
```

### Gap 5: Brand / Logo

Add to YAML:
```yaml
brand:
  name: EKF Group
  product-context: <description>
  logo:
    primary: assets/brand/ekf-logo.svg
    inverted: assets/brand/ekf-logo-inverted.svg
    favicon: assets/brand/favicon.svg
  clear-space:
    multiplier: 0.5
    based-on: logo-height
  minimum-size:
    desktop: 32px
    mobile: 24px
  do-not:
    - rotate
    - distort
    - recolor outside brand palette
    - apply effects (shadow, glow, outline)
```

Custom exporter generates `brand.json`. Storybook page renders this for designers.



## Recommendations

After establishing DESIGN.md:
- Suggest adding `npx @google/design.md lint` to pre-commit hook
- Suggest CI step that validates DESIGN.md and that exports are up-to-date
- If multiple themes (light/dark, brand variants): document the strategy (separate DESIGN.md files? token aliases?)
- For team projects: DESIGN.md becomes the contract between design and engineering - reviewed in PRs like code

## When NOT to use DESIGN.md

- Standalone HTML demos / sandboxes
- Notebook-style UI (Jupyter, Streamlit defaults)
- Backend-only projects (no UI)
- Projects intentionally using a fixed framework theme verbatim (e.g., raw shadcn defaults with no customization)

## Anti-patterns

- **Inventing tokens not in DESIGN.md.** If you need a color that doesn't exist, ASK to add it to DESIGN.md, then use it. Don't just hardcode.
- **Using DESIGN.md as documentation only.** It must be the source - exports are derived. If Tailwind config drifts, regenerate from DESIGN.md.
- **Multiple sources of truth.** No `tokens.css` AND `tailwind.config.js` AND `DESIGN.md` all hand-maintained. DESIGN.md is the source; exports are generated.
- **Skipping lint.** Broken token references silently propagate to UI. Always lint before commit.
- **Editing exports.** If you edit `tailwind.theme.json` directly, your edits are lost on next export. Edit DESIGN.md.
- **Editing compiled DESIGN.md.** If using master+product, the compiled file is generated. Edit `DESIGN.product.md` (for product-specific) or master (for org-wide).
- **Using brand color as severity.** `ekf-red` (`#C00000`) is brand. `severity-critical` (`#EF4444`) is alert. They look similar but mean different things. Use the right one for the context.

## Recommendations

After establishing DESIGN.md:
- Suggest adding `npx @google/design.md lint` to pre-commit hook
- Suggest CI step that validates DESIGN.md and that exports are up-to-date (see `examples/design-system/ci-templates/design-check.yml`)
- For multi-product orgs: extract master, set up `compile.mjs`, add CI propagation
- DESIGN.md becomes the contract reviewed in PRs like code

## When NOT to use DESIGN.md

- Standalone HTML demos / sandboxes
- Notebook-style UI (Jupyter, Streamlit defaults)
- Backend-only projects (no UI)
- Projects intentionally using a fixed framework theme verbatim (e.g., raw shadcn defaults with no customization)
