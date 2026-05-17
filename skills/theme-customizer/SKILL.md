---
name: theme-customizer
description: Author and apply theme variants (light/dark, brand) over a token contract.
when-to-use:
  - The user asks for "dark mode," a "brand theme," or to add a new theme variant.
  - A new sub-brand or white-label is being introduced.
when-not-to-use:
  - The user wants to override one component's color in one place — that's not theming; use a prop or className.
related:
  rules: [04-design-tokens, 06-styling-conventions]
  workflows: []
  skills: [component-creator, design-token-mapper]
---

# Theme Customizer

## Overview

A theme is a *swap of token values*. Components read tokens; themes set tokens. The component layer is theme-agnostic.

The skill covers:
- Adding a new theme (dark, high-contrast, brand variant).
- Wiring the runtime theme switch.
- Storybook integration for theme review.
- Detection of components that **branch on theme** (a code smell — they should read tokens).

## Inputs

- **Theme name** — `dark`, `acme-brand`, `high-contrast`.
- **Source** — design tokens to override (a JSON / CSS / TS source from design).
- **Activation** — class? attribute? media query?

## Outputs

- A new theme stylesheet or token module.
- Wiring in the root component / provider.
- A Storybook toolbar entry.

## Runbook

### Step 1. Verify the token contract

The system's token surface must already exist. If not, that's the prerequisite — escalate.

### Step 2. Map new values to existing token names

Themes do **not** add new token names. They override existing ones.

If a theme needs a token that doesn't exist, that's a *token gap* — file with the design system team. Do not invent in-theme tokens.

### Step 3. Theme implementation

#### CSS-attribute switching (recommended)

```css
/* tokens/themes/light.css (default in :root) */
:root {
  --color-bg-canvas: #ffffff;
  --color-fg-default: #1a1d21;
  --color-action-primary-default: #0052cc;
  /* ... */
}

/* tokens/themes/dark.css */
:root[data-theme="dark"] {
  --color-bg-canvas: #0f1115;
  --color-fg-default: #e8eaed;
  --color-action-primary-default: #4d8eff;
  /* ... */
}

/* tokens/themes/acme.css */
:root[data-theme="acme-light"] {
  --color-action-primary-default: #f97316;  /* Acme orange */
  /* color overrides only — spacing/radius shared */
}
```

#### Activation

```tsx
function ThemeProvider({ children, theme }: { children: ReactNode; theme: ThemeName }) {
  useLayoutEffect(() => {
    document.documentElement.setAttribute('data-theme', theme);
  }, [theme]);
  return <>{children}</>;
}
```

For SSR, set the attribute at first render via a `<script>` in `<head>` to avoid flash.

### Step 4. Persistence and OS preference

```ts
function getInitialTheme(): ThemeName {
  if (typeof window === 'undefined') return 'light';
  const stored = localStorage.getItem('theme');
  if (stored === 'light' || stored === 'dark') return stored;
  return matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
}
```

Listen for changes in case the user changes OS preference:

```ts
useEffect(() => {
  const mq = matchMedia('(prefers-color-scheme: dark)');
  const onChange = (e: MediaQueryListEvent) => {
    if (!localStorage.getItem('theme')) setTheme(e.matches ? 'dark' : 'light');
  };
  mq.addEventListener('change', onChange);
  return () => mq.removeEventListener('change', onChange);
}, [setTheme]);
```

### Step 5. SSR / hydration flash prevention

Inject the data-theme attribute before React hydrates:

```html
<script>
(function () {
  try {
    var t = localStorage.getItem('theme');
    if (!t) t = matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
    document.documentElement.setAttribute('data-theme', t);
  } catch {}
})();
</script>
```

Place this in the document `<head>` before any stylesheet links.

### Step 6. Storybook integration

In `.storybook/preview.ts`:

```tsx
import { withThemeByDataAttribute } from '@storybook/addon-themes';

export const decorators = [
  withThemeByDataAttribute({
    themes: { light: 'light', dark: 'dark', acme: 'acme-light' },
    defaultTheme: 'light',
    attributeName: 'data-theme',
  }),
];
```

A theme toolbar appears in every story. Pair with Chromatic modes for visual regression.

### Step 7. Detection — find components that branch on theme

Run:

```bash
grep -rn "theme === 'dark'" src/
grep -rn "useTheme" src/
grep -rn "prefers-color-scheme" src/
```

For each match, ask:
- Does this need to branch, or can a token swap do the job?
- If it must branch (e.g., swapping an SVG illustration), document the reason.

### Step 8. High-contrast

Tier the theme set:
- `light` (default)
- `dark`
- `light-high-contrast`
- `dark-high-contrast`

High-contrast themes ensure 7:1 contrast for text. Components shouldn't change — the tokens do.

### Step 9. Brand variants

For white-label or sub-brand themes:

- Override **only** the brand-relevant tokens (typically: `action-primary`, `action-secondary`, accent, fg-on-action).
- **Don't** override spacing, radius, type — those are system-level, not brand.

### Step 10. Verification

- Switch each theme in Storybook; visually confirm components render correctly.
- Run axe with each theme; confirm contrast still passes.
- Run visual regression across themes (Chromatic mode matrix).

## Patterns

### Pattern: Theme-aware decoration via CSS

```css
.banner {
  background-image: var(--banner-bg-image, url('/banners/default.svg'));
}

:root[data-theme="dark"] .banner {
  --banner-bg-image: url('/banners/dark.svg');
}
```

Even SVG swapping can be done via tokens — no component branching needed.

### Pattern: Mode-aware system color

```css
.surface {
  color-scheme: light dark;  /* lets the browser style native UI (scrollbars, form chrome) */
}
```

## Anti-patterns

- **Branching in JSX** (`theme === 'dark' ? '#fff' : '#000'`). Use tokens.
- **Theme as a prop** on individual components. Use the global provider.
- **Inventing tokens at the theme layer.** Themes only set existing names.
- **Per-component theme files.** Themes are global; components are theme-blind.

## Examples

- `examples/dark-theme.css`
- `examples/brand-theme.css`
- `examples/theme-provider.tsx`
- `examples/preview.ts` — Storybook integration.

## Verification

- [ ] New theme overrides only existing token names.
- [ ] No hydration flash (data-theme set pre-React).
- [ ] OS preference detected as initial theme.
- [ ] User override persisted in localStorage.
- [ ] Storybook shows the theme toolbar.
- [ ] Visual regression passes for every theme.
- [ ] No components grep for "theme === ...".

## Extending

> **TODO(customize):** If your tokens live in JS (Vanilla Extract, theme-ui), adapt the activation pattern. If you use CSS-in-JS, the swap happens via the runtime theme prop.
