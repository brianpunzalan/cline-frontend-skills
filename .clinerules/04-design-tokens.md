# Design Tokens

> **TODO(customize):** Edit the **Token surface** section below to match your token API.

Tokens are the contract between Design and Engineering. Hard-coded values silently break that contract.

## Token surface (customize per system)

This toolkit assumes tokens are exposed as **CSS custom properties** with a namespaced prefix:

```css
:root {
  /* Color */
  --color-bg-canvas: #ffffff;
  --color-bg-surface: #f7f8fa;
  --color-fg-default: #1a1d21;
  --color-fg-muted: #5b6470;
  --color-action-primary-default: #0052cc;
  --color-action-primary-hover: #003e99;
  --color-feedback-success-bg: #e6f4ea;
  --color-feedback-danger-fg: #b1241e;
  --color-border-default: #d6dae0;
  --color-border-focus: #0066ff;

  /* Spacing — 4-point scale */
  --space-0: 0;
  --space-1: 0.25rem;   /* 4 */
  --space-2: 0.5rem;    /* 8 */
  --space-3: 0.75rem;   /* 12 */
  --space-4: 1rem;      /* 16 */
  --space-6: 1.5rem;    /* 24 */
  --space-8: 2rem;      /* 32 */
  --space-12: 3rem;     /* 48 */

  /* Radius */
  --radius-none: 0;
  --radius-sm: 0.25rem;
  --radius-md: 0.5rem;
  --radius-lg: 0.75rem;
  --radius-full: 9999px;

  /* Typography */
  --font-family-sans: 'Inter', system-ui, sans-serif;
  --font-family-mono: 'JetBrains Mono', monospace;
  --font-size-xs: 0.75rem;
  --font-size-sm: 0.875rem;
  --font-size-md: 1rem;
  --font-size-lg: 1.125rem;
  --font-weight-regular: 400;
  --font-weight-medium: 500;
  --font-weight-semibold: 600;
  --line-height-tight: 1.25;
  --line-height-normal: 1.5;

  /* Shadow */
  --shadow-xs: 0 1px 2px rgba(0,0,0,0.04);
  --shadow-sm: 0 2px 4px rgba(0,0,0,0.06);
  --shadow-md: 0 4px 8px rgba(0,0,0,0.08);
  --shadow-lg: 0 12px 24px rgba(0,0,0,0.12);

  /* Motion */
  --duration-fast: 120ms;
  --duration-base: 200ms;
  --duration-slow: 300ms;
  --easing-standard: cubic-bezier(0.2, 0, 0, 1);
  --easing-emphasized: cubic-bezier(0.3, 0, 0, 1);

  /* Elevation / z-index */
  --z-base: 1;
  --z-dropdown: 1000;
  --z-overlay: 1100;
  --z-modal: 1200;
  --z-toast: 1300;
  --z-tooltip: 1400;
}
```

## Token tiers

The design system uses three tiers. Refer to them by their role:

1. **Reference tokens** — raw values (`--ref-color-blue-500`). **Engineers do not consume these directly.**
2. **System tokens** — semantic, role-based (`--color-action-primary-default`). **This is the consumption layer.**
3. **Component tokens** — component-scoped overrides (`--button-bg-primary`). **Use inside DS components only.**

When in doubt, use a **system token**.

## Selection rules

When picking a token, ask in order:

1. Is there a semantic role that matches? → use it (`--color-feedback-danger-fg` for an error).
2. Otherwise, is there a generic surface? → use it (`--color-bg-surface`).
3. Otherwise, **stop and ask** before introducing a new token.

## Forbidden literals

| Category | Forbidden | Use instead |
| --- | --- | --- |
| Color | `#aabbcc`, `rgb()`, `rgba()`, `hsl()`, `red`, `currentColor` (rarely OK) | `var(--color-*)` |
| Spacing (padding/margin/gap) | `4px`, `0.5rem`, `1em` for layout | `var(--space-*)` |
| Border radius | `4px`, `8px`, `50%` | `var(--radius-*)` |
| Box-shadow | inline shadows | `var(--shadow-*)` |
| Font size | `14px`, `1.125rem` | `var(--font-size-*)` |
| Font weight | `400`, `bold` | `var(--font-weight-*)` |
| Line height | `1.5` | `var(--line-height-*)` |
| Z-index | `10`, `999` | `var(--z-*)` |
| Animation duration | `200ms` | `var(--duration-*)` |
| Animation easing | `ease-out`, `cubic-bezier(...)` | `var(--easing-*)` |

**Allowed literals:**
- `0` (no exception needed)
- `1px` for hairline borders (paired with token color)
- `100%`, `auto`, `min-content` for sizing
- `transparent`, `inherit`, `initial`, `currentColor` (currentColor only when intentional)
- Negative spacing via `calc(var(--space-*) * -1)`

## How Cline should think about tokens

Before writing a CSS value, ask:

```
1. Is the property visual? (color/spacing/radius/shadow/type/motion)
2. If yes, is the value a literal?
3. If yes, resolve to a token. Search the token surface for the closest semantic match.
4. If no semantic match exists, stop and report — do not invent a token.
```

## Resolution table (examples)

| Design intent | Token |
| --- | --- |
| The page background | `var(--color-bg-canvas)` |
| A card background | `var(--color-bg-surface)` |
| Primary button background | `var(--color-action-primary-default)` |
| Primary button hover | `var(--color-action-primary-hover)` |
| Body text on canvas | `var(--color-fg-default)` |
| Secondary / helper text | `var(--color-fg-muted)` |
| Divider line | `var(--color-border-default)` |
| Focus ring | `var(--color-border-focus)` with `outline-offset` of `var(--space-1)` |
| Error message text | `var(--color-feedback-danger-fg)` |
| Success badge background | `var(--color-feedback-success-bg)` |

## TypeScript token access

If consumers also need tokens in JS (animations, canvas, etc.), expose a typed module:

```ts
// @yourco/tokens
export const tokens = {
  color: {
    bg: { canvas: 'var(--color-bg-canvas)', surface: 'var(--color-bg-surface)' },
    fg: { default: 'var(--color-fg-default)', muted: 'var(--color-fg-muted)' },
    action: { primary: { default: 'var(--color-action-primary-default)' } },
  },
  space: { 0: 'var(--space-0)', 1: 'var(--space-1)' /* ... */ },
} as const;
```

`as const` gives autocomplete + literal types for free.

## Theming hook

```tsx
<ThemeProvider theme="dark" brand="acme">
  <App />
</ThemeProvider>
```

Themes swap the `:root` token values via a `data-theme` attribute or class. Components never branch on theme — they consume the system tokens and let the theme decide.

## Detection — Cline's job at the start of any UI task

1. Grep for hex colors, `rgb(`, `rgba(`, and raw pixel padding in the target file. Report any findings.
2. Cross-check with `@yourco/tokens` exports. Anything in the file that maps to an existing token is a refactor target.
3. Anything that doesn't map → flag for design review.
