---
description: Implement frontend pixel-equivalent to a provided mockup. Extracts tokens, builds components in isolation, verifies side-by-side.
argument-hint: [mockup file path or description, optional]
---

# /implement-mock command

Mockup: **$ARGUMENTS** (or attached image / Figma link in conversation)

Invoke the `mock-implementer` sub-agent. It will:

1. Receive the mockup
2. Apply `mock-fidelity` skill:
   - Extract design tokens (colors, typography, spacing, radius, shadows)
   - Save to `tokens.css` (or framework equivalent)
3. Build component inventory
4. Build each component in isolation (Storybook / preview page)
5. Compose pages
6. Take screenshots at the same viewport as the mockup
7. Side-by-side compare with the mockup
8. Document any deviations in `docs/design/<feature>-fidelity-notes.md`

End state: frontend that matches the mockup pixel-by-pixel, with screenshots and deviation notes.
