---
name: component-creator
description: Scaffold a new React component that is accessible, token-compliant, and conforms to the design system's component patterns.
when-to-use:
  - The user asks for a new component, primitive, or UI widget.
  - The `/new-component`, `/new-compound-component`, or `/new-page` workflows are running.
  - A migration produces a new wrapper.
when-not-to-use:
  - The user only needs to tweak an existing component — use `/refactor-component`.
  - The need is purely a layout primitive that the DS already exports (use it directly).
related:
  rules: [00-design-system-overview, 01-react-conventions, 02-typescript-conventions, 03-accessibility-wcag, 04-design-tokens, 05-component-patterns, 06-styling-conventions, 07-testing-standards, 08-storybook-standards]
  workflows: [new-component, new-compound-component, new-page, migrate-component, refactor-component]
  skills: [a11y-auditor, design-token-mapper, storybook-writer, component-tester]
---

# Component Creator

## Overview

Creates a fully-formed React component: file layout, types, accessible markup, token-driven styles, Storybook story, and tests. The output is the bar; the runbook ensures every output clears it.

The skill assumes the rules in `.clinerules/` are loaded and acts as the *executive function* that consults the right rules at the right time.

## Inputs

| Field | Format | Example |
| --- | --- | --- |
| Name | PascalCase | `OrderCard` |
| Category | primitive / composite / layout / feedback / navigation / form-input / overlay | `composite` |
| Underlying element | HTML tag the root should render | `article` |
| Variants | discriminated union members | `'pending' \| 'shipped' \| 'delivered'` |
| Sizes | optional union | `'sm' \| 'md' \| 'lg'` |
| States | which states it must support | `default, hovered, focused, disabled` |
| Compound parts | for compound components | `Header, Body, Footer, Actions` |
| Slots | named insertion points (non-compound) | `iconStart, iconEnd` |
| Behavior | interactions and side effects | "Clicking triggers `onSelect(id)`" |

If any field is missing and not obvious, ask the user via a single `AskUserQuestion` batch.

## Outputs

A directory under `src/components/<Name>/`:

```
src/components/<Name>/
├── index.ts
├── <Name>.tsx
├── <Name>.module.css
├── <Name>.test.tsx
├── <Name>.stories.tsx
└── <Name>.mdx (optional, for composite components)
```

## Runbook

### Step 1. Reconnaissance

Before generating files:

1. Read `package.json` and identify the DS package (`@yourco/ui` or equivalent).
2. List files in `src/components/` and pick a structurally similar component as a reference.
3. Read the closest sibling's `.tsx`, `.module.css`, `.stories.tsx`, `.test.tsx` to match style.
4. Identify the token surface (CSS Modules + custom properties, Tailwind theme, etc.).

If the design system is unclear or absent, **stop and ask**. Do not guess.

### Step 2. Plan

Write a short inline plan (don't create a doc):

```
Component: OrderCard (composite, <article>)
Variants: status: 'pending' | 'shipped' | 'delivered' | 'cancelled'
Compound: <OrderCard.Header>, <OrderCard.Body>, <OrderCard.Footer>
DS primitives consumed: Stack, Badge, Text, Heading, Button
Tokens consumed: --color-bg-surface, --color-border-default, --radius-md, --space-2..6
A11y: <article> with aria-labelledby; focus visible; status badge with text + color.
States: default, hovered (bg shift), focused (outline), pressed, disabled
Files: index.ts, OrderCard.tsx, OrderCard.module.css, OrderCard.test.tsx, OrderCard.stories.tsx
```

### Step 3. Generate types

Start with the prop types — they drive everything else.

```ts
export type OrderCardProps = {
  status: 'pending' | 'shipped' | 'delivered' | 'cancelled';
  children: React.ReactNode;
} & Omit<React.HTMLAttributes<HTMLElement>, 'children'>;
```

Intersect with the underlying HTML element's props (minus the ones you redefine).

### Step 4. Generate the component

Apply the template at `templates/component.tsx.template`, adapted to the plan. Key invariants:

- `React.forwardRef` if the root is interactive or commonly ref'd.
- `className` accepted and `clsx`-composed onto the root.
- HTML attributes spread on the root via `{...rest}` AFTER your own props (so consumers can't break your invariants).
- Tokens only — no hex, no raw pixels for spacing.
- `useId` for any ARIA relationship between sub-elements.
- Compound parts attached via `Object.assign(Root, { Header, Body, Footer })`.

### Step 5. Generate styles

Apply the template at `templates/component.module.css.template`. Key invariants:

- BEM-lite class names (`.root`, `.root--<variant>`, `.icon`).
- `var(--*)` for every visual property.
- Logical CSS properties (`padding-inline-start`).
- `:focus-visible` for focus rings, not `:focus`.
- `@media (prefers-reduced-motion: reduce)` to disable non-essential animation.

### Step 6. Generate the story

Use the `storybook-writer` skill. Required stories: `Default`, `AllVariants` (or `AllStates`), `Playground`, plus dedicated stories for each non-trivial state.

### Step 7. Generate the test

Use the `component-tester` skill. Required tests: rendering, each variant, mouse + keyboard interactions, each state, `axe` audit.

### Step 8. Wire the `index.ts`

```ts
export { OrderCard } from './OrderCard';
export type { OrderCardProps } from './OrderCard';
```

### Step 9. Verify

- `pnpm typecheck` (or `tsc --noEmit`).
- `pnpm test src/components/<Name>`.
- `pnpm lint --fix src/components/<Name>`.
- `pnpm storybook` opens with the new stories visible (skip if no dev server desired).

### Step 10. Report

```
Created src/components/OrderCard/ with:
- OrderCard.tsx (1 root component, 3 compound parts)
- OrderCard.module.css (4 variants, 3 states)
- OrderCard.test.tsx (12 tests, all passing)
- OrderCard.stories.tsx (5 stories, axe clean)

Tokens consumed:
- Color: --color-bg-surface, --color-border-default, --color-feedback-*
- Spacing: --space-2, --space-3, --space-4
- Radius: --radius-md

A11y guarantees:
- <article> root with aria-labelledby to inner Heading
- Status badge uses text + color (not color alone)
- Focus visible on interactive footer actions

Open questions for design:
- Should the "cancelled" status use --color-feedback-danger-bg (currently --color-bg-muted)?
```

## Patterns

### Pattern: Polymorphic root

```tsx
type TextProps<E extends React.ElementType = 'span'> = {
  as?: E;
  size?: 'sm' | 'md' | 'lg';
  color?: 'default' | 'muted' | 'inverse';
  children?: React.ReactNode;
} & Omit<React.ComponentPropsWithoutRef<E>, 'as' | 'children' | 'color'>;

export function Text<E extends React.ElementType = 'span'>({
  as,
  size = 'md',
  color = 'default',
  className,
  ...rest
}: TextProps<E>) {
  const Component = as ?? 'span';
  return <Component className={clsx(styles.root, styles[`size-${size}`], styles[`color-${color}`], className)} {...rest} />;
}
```

### Pattern: Compound with context

```tsx
const TabsContext = createContext<TabsContextValue | null>(null);
const useTabsContext = () => {
  const ctx = useContext(TabsContext);
  if (!ctx) throw new Error('Tabs.* must be used within <Tabs>');
  return ctx;
};

export const Tabs = Object.assign(TabsRoot, { List: TabsList, Tab: TabsTab, Panel: TabsPanel });
```

### Pattern: Controlled / uncontrolled

```tsx
function useControllableState<T>({ value, defaultValue, onChange }: {
  value?: T; defaultValue: T; onChange?: (next: T) => void;
}): [T, (next: T) => void] {
  const [internal, setInternal] = useState<T>(defaultValue);
  const isControlled = value !== undefined;
  const current = isControlled ? value : internal;
  const setCurrent = useCallback((next: T) => {
    if (!isControlled) setInternal(next);
    onChange?.(next);
  }, [isControlled, onChange]);
  return [current, setCurrent];
}
```

## Anti-patterns

- **Generating a primitive that the DS already exports.** Always check first.
- **Skipping `forwardRef` on interactive elements.** Consumers will need refs for focus management.
- **Using `data-testid` to anchor tests.** Use semantic queries.
- **Adding `style={{ color: '#... '}}`.** Token violation.
- **Defining a new variant via a boolean prop (`isLoud`).** Use a union (`variant: 'loud' | 'quiet'`).

## Templates

- `templates/component.tsx.template` — function component skeleton.
- `templates/component.module.css.template` — CSS Module skeleton.
- `templates/component.test.tsx.template` — Vitest + RTL skeleton.
- `templates/component.stories.tsx.template` — CSF3 skeleton.
- `templates/compound-component.tsx.template` — compound pattern skeleton.
- `templates/polymorphic-component.tsx.template` — polymorphic pattern skeleton.
- `templates/index.ts.template` — re-export skeleton.

## Examples

- `examples/Button.tsx` — primitive with variants and sizes.
- `examples/Card.tsx` — compound with header/body/footer.
- `examples/Text.tsx` — polymorphic with size/color.
- `examples/Disclosure.tsx` — controlled/uncontrolled state.

## Verification

Before reporting done:

- [ ] Folder structure matches sibling conventions.
- [ ] Prop types intersect with HTML attributes (where applicable).
- [ ] `className`, `ref`, `style` accepted and forwarded.
- [ ] Tokens consumed; no literals.
- [ ] `forwardRef` if interactive.
- [ ] Stories include `Default`, `AllVariants`, states, and `Playground`.
- [ ] Tests cover variants, mouse, keyboard, states, `axe`.
- [ ] `pnpm typecheck` and `pnpm test` pass.
- [ ] No new lint errors.

## Extending

> **TODO(customize):** Teams may want to add:
> - A house-style "telemetry" snippet to every component (impressions, clicks).
> - A specific i18n provider import.
> - A `useTracker` hook auto-imported for navigable elements.
> Edit the templates in `templates/` to encode these defaults.
