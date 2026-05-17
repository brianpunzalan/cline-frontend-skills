# Styling Conventions

> **TODO(customize):** Pick the styling solution your team uses and trim the others.

## Approved styling solutions

The toolkit assumes **CSS Modules with design tokens** as the default. Alternatives are listed for teams that have committed differently:

| Solution | When to use |
| --- | --- |
| **CSS Modules** *(default)* | Most projects. Static, predictable, RSC-safe. |
| Vanilla Extract | Type-safe styles, complex theme variants, shared style libraries. |
| Tailwind CSS | Greenfield apps with strict utility discipline + design tokens via `@layer`. |
| CSS-in-JS (Emotion/Styled) | Only when dynamic style props are essential — generally avoid in 2024+ for SSR/RSC concerns. |

Whichever the project uses, **rules below apply uniformly**: tokens only, BEM-ish class naming, no arbitrary values.

## File location and naming

- `Button.module.css` lives next to `Button.tsx`.
- Class names inside the CSS Module use **BEM-lite**:
  - Block: `.root`
  - Element: `.icon`, `.label`
  - Modifier: `.root--primary`, `.root--disabled`

```css
/* Button.module.css */
.root {
  display: inline-flex;
  align-items: center;
  gap: var(--space-2);
  padding: var(--space-2) var(--space-4);
  border-radius: var(--radius-md);
  font-weight: var(--font-weight-medium);
  transition: background var(--duration-fast) var(--easing-standard);
}

.root--primary {
  background: var(--color-action-primary-default);
  color: var(--color-fg-on-action);
}

.root--primary:hover {
  background: var(--color-action-primary-hover);
}

.icon {
  display: inline-flex;
  width: var(--space-4);
  height: var(--space-4);
}
```

## Class composition in TSX

Use `clsx` (or `cn`) — never string concatenation:

```tsx
import clsx from 'clsx';
import styles from './Button.module.css';

<button
  className={clsx(
    styles.root,
    styles[`root--${variant}`],
    isLoading && styles['root--loading'],
    className,
  )}
/>
```

Always accept and forward an external `className` so consumers can override.

## Style prop

- **Permitted** for one-off layout coordination (positioning of a portal, runtime-computed transforms).
- **Forbidden** for any visual property that has a token (`color`, `padding`, `font-size`, etc.).
- Inline color/spacing is the most common token violation — Cline must flag this.

## Layout primitives

Prefer DS layout primitives over hand-rolled flex:

```tsx
// ✅
<Stack gap="md" direction="row" align="center">
  <Icon /><Text>Hello</Text>
</Stack>

// ❌
<div style={{ display: 'flex', gap: 16, alignItems: 'center' }}>
  <Icon /><Text>Hello</Text>
</div>
```

Standard primitives expected from the system:
- `<Box>` — token-aware div
- `<Stack>` — flex with `direction`, `gap`, `align`, `justify`
- `<Inline>` — horizontal stack with wrapping
- `<Grid>` — CSS grid wrapper
- `<Cluster>` — flex-wrap with gap (tags, chips)
- `<Center>` — both-axes centering
- `<Spacer>` — explicit empty space (use sparingly)

## Responsive design

- **Mobile-first**: base styles target the smallest viewport; layer up via min-width queries.
- **Container queries** preferred for component-internal responsiveness; media queries for page-level.
- **Breakpoints come from tokens** (`--breakpoint-sm`, `--breakpoint-md`, `--breakpoint-lg`).

```css
.root {
  flex-direction: column;
}

@container (min-width: 480px) {
  .root {
    flex-direction: row;
  }
}
```

## Dark mode

Driven by a `[data-theme="dark"]` attribute on `<html>`. Components do **not** branch on theme — tokens swap underneath.

```css
:root[data-theme="dark"] {
  --color-bg-canvas: #0f1115;
  --color-fg-default: #e8eaed;
}
```

If a component **must** be theme-aware (e.g., to swap an SVG), use `useTheme()` from the DS, not media queries.

## Animation

- Honor `prefers-reduced-motion`:
  ```css
  @media (prefers-reduced-motion: reduce) {
    .root { transition: none; }
  }
  ```
- Use motion tokens (`--duration-*`, `--easing-*`).
- For complex sequences, use the DS-provided motion library (Framer Motion is the common choice; check if the DS exposes a wrapper).

## CSS pitfalls

- **No descendant selectors that escape the module** (`:global` is a last-resort escape hatch).
- **No `!important`** — if you need it, the architecture is wrong.
- **No `position: fixed/absolute` without z-index from tokens.**
- **No `width: 100vw`** — causes horizontal scroll with scrollbar. Use `100%`.
- **No `100vh` for full-screen on mobile** — use `100dvh` or `100lvh`.
- **`overflow: hidden`** must be intentional; it kills tooltips, popovers, and shadows.

## Tailwind escape hatch (if used)

If the project is Tailwind:

- Tokens become Tailwind theme entries (`theme.colors.action.primary.DEFAULT`).
- Arbitrary values (`bg-[#aabbcc]`) are **forbidden**.
- `@apply` is allowed only inside CSS Modules or `@layer components`.
- Use `clsx` / `tailwind-merge` for class composition.

## Vanilla Extract escape hatch (if used)

- Theme contract via `createThemeContract`.
- Recipes via `@vanilla-extract/recipes`.
- Variants typed end-to-end.

## Verification

Cline must check styles for:

1. No raw colors or numeric pixel padding/margin.
2. `clsx` (or equivalent) used — no manual `${a} ${b}` strings.
3. `className` is accepted and forwarded.
4. Dark mode works (tokens, not hard-coded colors).
5. Container/media queries use breakpoint tokens.
