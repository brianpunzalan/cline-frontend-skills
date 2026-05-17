---
name: design-token-mapper
description: Translate design intent (hex colors, raw pixels, named shadows) into the system's design tokens. Flag values that have no token.
when-to-use:
  - The user pastes a design spec, Figma export, or CSS snippet with literal values.
  - The /audit-design-tokens or /figma-to-component workflows are running.
  - A migration encounters legacy hard-coded values.
when-not-to-use:
  - The literal is intentionally raw (e.g., `1px` border, `0`, `100%`).
related:
  rules: [04-design-tokens, 06-styling-conventions]
  workflows: [audit-design-tokens, figma-to-component, migrate-component]
  skills: [component-creator, design-system-migrator]
---

# Design Token Mapper

## Overview

Resolves a literal value (`#0066ff`, `16px`, `0 4px 8px rgba(0,0,0,0.1)`) to the closest existing token in the system. Surfaces values that have **no** semantic match so a human can decide.

The skill prefers **semantic** over **reference** tokens — `--color-action-primary-default` is correct, not `--ref-color-blue-500`, even when both resolve to the same value.

## Inputs

- A literal value (CSS or JS).
- The **property** the literal is applied to (color / background / padding / radius / shadow / etc.).
- (Optional) **Context** — the role of the element ("primary CTA", "card surface", "subtle divider"). Improves semantic match.

## Outputs

For each literal:

```
Literal: #0066ff (color)
Context: primary button background
Match: var(--color-action-primary-default)
Confidence: high (exact value match + semantic match)
Notes: —
```

If no match:

```
Literal: #FFFAE6 (background-color)
Context: tooltip background on a warning
Match: none
Closest reference: --ref-color-yellow-50 (#FFFAE6) — same value
Recommendation: Likely missing a "warning surface" semantic token. Propose:
  --color-feedback-warning-bg: #FFFAE6
File a token request before merging.
```

## Runbook

### Step 1. Identify the token surface

Read the project's token file (CSS, TS, or JSON). Build a flat map of token name → resolved value, including alias chains.

If you can't find the token surface, ask the user to point at it or fall back to the example surface in `.clinerules/04-design-tokens.md`.

### Step 2. Categorize the literal

| Property | Category |
| --- | --- |
| `color`, `background`, `background-color`, `border-color`, `outline-color`, `fill`, `stroke` | color |
| `padding*`, `margin*`, `gap`, `top`/`right`/`bottom`/`left` | spacing |
| `border-radius` | radius |
| `box-shadow` | shadow |
| `font-size`, `font-weight`, `line-height`, `letter-spacing`, `font-family` | typography |
| `z-index` | z-index |
| `transition`, `animation` (duration, easing parts) | motion |

### Step 3. Match by value, then by semantic role

For each token in the category:

1. Normalize the literal (`#fff` → `#ffffff`, `rgb(0,0,0)` → `#000000`, `0.5rem` → token's unit).
2. Exact value match → high confidence.
3. Approximate match (within 1 unit on the scale; e.g., `14px` → `space-3 (12px)` or `space-4 (16px)`) → low confidence with both candidates.
4. No value match → fall through to semantic match using context.

For semantic matching, use the role hints:

| Context cue | Likely semantic token |
| --- | --- |
| "page background" | `--color-bg-canvas` |
| "card / surface" | `--color-bg-surface` |
| "muted / secondary text" | `--color-fg-muted` |
| "primary CTA" | `--color-action-primary-default` |
| "danger / error" | `--color-feedback-danger-*` |
| "success" | `--color-feedback-success-*` |
| "warning" | `--color-feedback-warning-*` |
| "info" | `--color-feedback-info-*` |
| "divider" | `--color-border-default` |
| "focus" | `--color-border-focus` |

### Step 4. Report confidence

- **High** — exact value match + role match.
- **Medium** — exact value match, no clear role match.
- **Low** — approximate value match.
- **None** — no match; needs human decision.

### Step 5. Handle no-match cases

When no token matches:

1. **Check** if the literal is reasonable to keep (`1px` border, `0`, `100%`, `transparent`).
2. **If not reasonable**, surface as a "token gap" — likely a missing semantic token. Suggest a name.
3. **Never invent a new token** in code. File the request (a `TOKEN-REQUEST.md` line, an Issue, a Slack thread).

### Step 6. Apply

If running in `fix` mode and confidence is High:

- Replace the literal with `var(--token-name)`.
- Run typecheck and tests on the file.

If confidence is Medium or Low:

- Report; do not apply.

## Patterns

### Pattern: Spacing approximation

```
Found: padding: 14px
Closest tokens: --space-3 (12px), --space-4 (16px)
Confidence: low
Recommendation:
- If part of a tight, dense card → --space-3
- If part of a comfortable button → --space-4
Ask design which is intended; do not silently snap.
```

### Pattern: Composite shadow

```
Found: box-shadow: 0 1px 2px rgba(0,0,0,0.04), 0 2px 4px rgba(0,0,0,0.06);
Tokens that match this composition:
  --shadow-xs: 0 1px 2px rgba(0,0,0,0.04);
  --shadow-sm: 0 2px 4px rgba(0,0,0,0.06);
Match: var(--shadow-sm)  (matches the second layer; first layer ≈ --shadow-xs)
Recommendation: This is two stacked tokens. Replace with: var(--shadow-xs), var(--shadow-sm);
```

### Pattern: Off-grid spacing in a frequently-used component

```
Found: padding: 14px on Button (3 instances across 2 files)
Closest tokens: --space-3 (12px) or --space-4 (16px)

This is a small, frequently-used component. The 14px likely represents an intentional design decision (visual height of 32px). Flag for design review rather than snapping.
```

## Anti-patterns

- **Snapping silently** when no exact match. The off-grid value might be intentional.
- **Choosing a reference token (`--ref-color-blue-500`) when a semantic token exists.** Always prefer semantic.
- **Inventing token names.** Tokens are governed; new ones go through the system team.

## Examples

- `examples/before-after-button.css` — token replacement for a Button.
- `examples/composite-shadow.css` — multi-layer shadow resolution.
- `examples/off-grid-spacing.md` — handling off-grid values.

## Verification

- [ ] Every replacement is a token, not a reference value.
- [ ] Every unconfident replacement is reported, not applied.
- [ ] Token gaps are documented for design follow-up.
- [ ] Replacements preserve the original visual intent (verify in Storybook).

## Extending

> **TODO(customize):** Edit the semantic-cue table in Step 3 to match your token namespace. If your system uses `theme.colors.action.primary.default` instead of `--color-action-primary-default`, update the format in the report.
