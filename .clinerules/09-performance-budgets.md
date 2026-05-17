# Performance Budgets

## Budget table (customize per product)

| Metric | Target | Hard limit |
| --- | --- | --- |
| LCP (Largest Contentful Paint) | < 2.0s | < 2.5s |
| INP (Interaction to Next Paint) | < 150ms | < 200ms |
| CLS (Cumulative Layout Shift) | < 0.05 | < 0.1 |
| TTFB (Time to First Byte) | < 400ms | < 800ms |
| Initial JS bundle (gzip) | < 150 KB | < 200 KB |
| Per-route JS chunk (gzip) | < 50 KB | < 100 KB |
| Initial CSS (gzip) | < 30 KB | < 50 KB |
| Single image | < 200 KB | < 500 KB |
| Total fonts | < 100 KB | < 200 KB |

Budget failures block CI.

## Bundle hygiene

- **No barrel files for icon libraries**: import per-icon (`import { Plus } from '@yourco/icons'` — and verify the package supports tree-shaking).
- **Lazy-route everything below the fold**: `React.lazy()` + `Suspense` for route boundaries, modals, drawers.
- **Code-split heavy deps**: chart libraries, markdown renderers, code editors. Import inside the component that needs them, not at module top.
- **Audit duplicates**: `npx duplicate-package-checker-webpack-plugin` (or vite equivalent) on every CI run.
- **Tree-shake-friendly authoring**: pure ESM, no side effects in module init (`"sideEffects": false` in `package.json` for libraries).

## Image strategy

- Use `<img>` with `srcset`, `sizes`, `loading="lazy"` (except the LCP image — `fetchpriority="high"`).
- Prefer AVIF then WebP, with PNG/JPG fallback.
- Use `width` and `height` to reserve aspect ratio and avoid CLS.
- Use the framework image component when available (`next/image`, `<Image>` from the DS).

## Fonts

- Self-host or use a CDN with `font-display: swap`.
- Preload only the critical face: `<link rel="preload" as="font" type="font/woff2">`.
- Subset to the characters actually used.
- Variable fonts when supported, single file vs multiple weights.

## React perf checklist

Before declaring a component "done", confirm:

- [ ] No top-level work in render (sorts, filters of large lists).
- [ ] `key` props on lists are stable IDs, not array indices.
- [ ] Big lists are virtualized.
- [ ] Context value is memoized when the consumer is rendered often.
- [ ] Event handlers passed to memoized children are wrapped in `useCallback` *only when* the child is `React.memo`.
- [ ] No state in a parent that should be local to a child (otherwise the whole tree re-renders on every keypress).

## Diagnosing slowness

When the user says "this page is slow", in order:

1. Lighthouse run on the deployed preview.
2. React DevTools Profiler — find components that render too often or for too long.
3. Chrome Performance trace — long tasks, layout thrashing.
4. Network panel — waterfall, blocking requests.

Report findings before changing code. Don't shotgun `useMemo`.

## Common offenders and fixes

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Whole page re-renders on input | State lives too high | Lift state down |
| Janky scroll | Layout in render | Virtualize, avoid `position: sticky` heavy children |
| Slow first paint | Big initial bundle | Code-split, defer non-critical |
| Layout shift on font load | No fallback metrics | `size-adjust`, `ascent-override` |
| Slow autocomplete | Sync filter of 10k items | Debounce + Web Worker |
| Image popping in | No `width`/`height` | Set dimensions or `aspect-ratio` |

## Long-running tasks

- Anything > 50ms on the main thread is "long". Aim for everything to be < 16ms.
- Move CPU-bound work to a Web Worker (`comlink` is the common wrapper).
- For data shaping, use `useDeferredValue` and `useTransition` to keep input responsive.

## Network

- Parallelize, don't serialize: `Promise.all` for independent requests.
- Use HTTP/2 + push when serving the shell.
- Cache aggressively at the edge.
- Use TanStack Query's `staleTime` to avoid refetch storms.

## Verification

Cline must run before reporting work complete (when applicable):

1. `pnpm build` succeeds.
2. `pnpm analyze` (or equivalent) — diff bundle sizes vs main.
3. Lighthouse CI — diff scores.
4. Storybook `chromatic` — no unintended visual changes.
