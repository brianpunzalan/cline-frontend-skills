# /figma-to-component

Translate a Figma frame or component specification into a React component spec, then scaffold the component.

## Inputs

- **Figma frame URL** or **screenshot path** or **description**.
- (Optional) **Component name suggestion**.

> **TODO(customize):** If your team uses the Figma MCP server or a Figma → code plugin, document the integration here and adapt the steps to consume its output instead of asking the user.

## Steps

### 1. Acquire the spec

If a URL is provided:
- Note: this workflow does not have direct Figma API access by default.
- Ask the user to paste the layer's text content, dimensions, variants, and any annotations.
- Ideal: ask for a screenshot or PDF export of the frame.

If a screenshot is provided:
- Read it via the multimodal vision capability.
- Extract: visible text, layout structure, components used, repeated patterns.

If a description is provided:
- Echo back the inferred structure and confirm.

### 2. Decompose

Identify:

| Question | Why it matters |
| --- | --- |
| What is the **primary purpose**? | Drives the semantic root element |
| What **DS primitives** are visible? | Reuse vs re-implement |
| What's the **variant matrix**? | Drives prop API |
| What's the **content variability**? | Drives layout strategy |
| What **states** are shown? | Default / hover / focus / disabled / loading / error / empty |
| Any **responsive** changes? | Container vs media queries |
| Any **motion** annotations? | Duration / easing tokens |
| **Accessibility** annotations? | Roles, names, keyboard, focus |

### 3. Token mapping pass

For each visible style:

- Color → look up in token table.
- Spacing → snap to nearest token (note off-grid values).
- Radius / shadow / type → token.

If a value has no token, **flag it** — likely needs a new token or a design conversation.

### 4. Produce a written spec

Before generating code, write the spec inline:

```
Component: OrderCard
Purpose: Summarize an order in a list.

Root: <article>
Variants:
- status: 'pending' | 'shipped' | 'delivered' | 'cancelled'
- density: 'compact' | 'comfortable'

Anatomy:
- Header: order number + status badge
- Body: customer, total, item count
- Footer: actions (View, Track, Cancel)

Tokens:
- bg: var(--color-bg-surface)
- border: 1px solid var(--color-border-default)
- radius: var(--radius-md)
- padding: var(--space-4) (comfortable) / var(--space-2) (compact)

DS primitives:
- Stack, Badge, Text, Button

States:
- hover: bg → --color-bg-surface-hover
- focused: outline-color var(--color-border-focus)

A11y:
- Article role with implicit aria-labelledby pointing to order number.
- Action buttons keyboard-reachable.
- Status badge has both color and text (color is not the sole indicator).

Responsive:
- Below 480px: Footer wraps to its own line.
```

### 5. Confirm with the user

Show the spec. Ask:

- Did I get the variants right?
- Did I match the tokens? (Flag any guesses.)
- Are there interactions not visible in the static frame?

### 6. Hand off to `/new-component`

Once confirmed, invoke `/new-component` with the spec as the prompt. The new-component workflow handles the scaffold + story + test + a11y guarantees.

### 7. Verify against the frame

After scaffolding:

- Take a screenshot via Storybook.
- Place it next to the Figma frame.
- Diff:
  - Layout dimensions.
  - Colors (eye-check; tokens should be exact).
  - Type sizes and line heights.
  - Spacing.
- Note differences. Some are bugs in the implementation, some are bugs in the design (typically not bugs — discrepancies to surface).

### 8. Self-review

- [ ] Tokens used everywhere; no hex colors.
- [ ] DS primitives leveraged.
- [ ] Variants codified.
- [ ] States all reachable.
- [ ] A11y assumptions stated and respected.
- [ ] Open questions for design listed.

## Related

- Workflow: `/new-component`
- Skill: `skills/design-token-mapper/SKILL.md`
- Tooling: Figma's "Code Connect" if available — the team's Figma library should declare which Figma components map to which DS primitives.
