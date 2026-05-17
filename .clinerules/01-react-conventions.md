# React Conventions

## Component shape

- **Function components only.** No class components in new code.
- **Named exports** for components. Default exports are reserved for route modules and lazy boundaries.
- **One component per file.** Compound sub-components live with their parent (`Tabs.tsx` exports `Tabs`, `Tabs.List`, `Tabs.Tab`, `Tabs.Panel`).
- **Co-located files** for a component: `Button/index.ts`, `Button/Button.tsx`, `Button/Button.module.css`, `Button/Button.test.tsx`, `Button/Button.stories.tsx`.

```
src/components/Button/
├── index.ts                # re-export only
├── Button.tsx              # implementation
├── Button.module.css       # styles
├── Button.test.tsx         # tests
├── Button.stories.tsx      # storybook
└── Button.types.ts         # types (only if substantial)
```

## Hook rules

- Hooks live in `src/hooks/` if shared, or co-located with the consuming component if private.
- Custom hooks start with `use`. The return shape is documented in JSDoc when non-obvious.
- Rules-of-hooks lint (`react-hooks/rules-of-hooks` + `react-hooks/exhaustive-deps`) must pass.
- Prefer one effect per concern. Effects with three responsibilities should be three effects.
- A `useEffect` that ends in `set<State>` is suspicious — derive instead, or move into an event handler.

## Composition over configuration

Prefer **slots** and **children** over an exploding prop API.

```tsx
// ❌ avoid
<Card title="..." subtitle="..." action={<Button />} footer={<Meta />} />

// ✅ prefer
<Card>
  <Card.Header>
    <Card.Title>...</Card.Title>
    <Card.Subtitle>...</Card.Subtitle>
    <Card.Actions><Button /></Card.Actions>
  </Card.Header>
  <Card.Body>...</Card.Body>
  <Card.Footer><Meta /></Card.Footer>
</Card>
```

## Controlled vs uncontrolled

- For form inputs, support **both** controlled and uncontrolled usage when the system component supports it.
- Document which mode each prop assumes (`value` + `onChange` → controlled, `defaultValue` → uncontrolled).
- Never mix the two in the same instance.

## State location

| State type | Where it lives |
| --- | --- |
| UI-local (open/closed, hover, focus) | `useState` in the component |
| Cross-component, same subtree | Lift to nearest common ancestor, or Context |
| Server data | `useQuery` / `useSuspenseQuery` |
| Cross-route global | Zustand store |
| URL-driven | `useSearchParams` (router-aware hooks) |

## Re-render hygiene

- Memoize expensive child trees with `React.memo` **only after measuring**.
- `useMemo` and `useCallback` are not free — apply when:
  - The value is referenced in a dependency array of an effect downstream.
  - The child is wrapped in `React.memo`.
  - A profiler trace shows the cost.
- Otherwise, omit. Premature memoization adds noise without measurable benefit.

## Refs

- Prefer `useRef` over imperative DOM access.
- For DS components that need to expose a ref, use `forwardRef` + `useImperativeHandle` only when exposing a deliberate imperative API.
- `forwardRef` is required for any component that wraps an interactive element (so consumers can attach refs for focus management).

## Suspense and error boundaries

- Wrap data-loading boundaries in `<Suspense>` with a skeleton from the DS.
- Wrap each route in an `<ErrorBoundary>` from the DS.
- Server components (if Next.js / Remix) should not import client-only hooks unless inside a `"use client"` boundary.

## Forbidden patterns

- `componentDidMount`, `componentWillUnmount`, etc. — class lifecycle is gone.
- Direct DOM manipulation via `document.querySelector` inside React render.
- `dangerouslySetInnerHTML` without a sanitization step (DOMPurify or equivalent).
- `eval`, `new Function`, or runtime template compilation.
- Wrapping `<a href>` in `<button>` or vice-versa.
- Mixing `Link` and `<a>` for internal navigation. Use the router primitive.
