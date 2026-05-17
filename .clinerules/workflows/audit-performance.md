# /audit-performance

Diagnose React performance issues — render hot spots, bundle bloat, slow effects.

## Inputs

- **Target** — component, page, or route.
- (Optional) **Symptom** — "slow first paint", "janky scroll", "input lag", "high memory".

## Steps

### 1. Triage by symptom

| Symptom | First-line investigation |
| --- | --- |
| Slow first paint | Bundle analyzer; preloaded resources; LCP image |
| Janky scroll | Long tasks; sticky elements; large lists without virtualization |
| Input lag | Context spreading; unmemoized expensive components; sync filter of large lists |
| Tab freeze | Memory leaks; infinite loops in effects; runaway subscriptions |
| High memory | Untracked refs; subscriptions not cleaned up; cached large objects |

### 2. Static analysis pass

For the target component(s), grep for:

- **Top-level work in render:** `\.sort(\|.filter(\|.map(` chained on a prop and not memoized → suspect.
- **Array index as `key`:** `key=\{i\}` or `key=\{index\}` → suspect for list items that re-order.
- **Big object literals in render:** `style=\{\{` with many props → re-renders trigger downstream re-renders.
- **Context value built in render:** `<Provider value={{ a, b }}>` → every consumer re-renders.
- **Effects with missing or wrong deps:** stale closures or infinite loops.
- **Subscriptions / timers without cleanup.**

### 3. Bundle analysis

- Run `pnpm build` and `pnpm analyze` (or equivalent).
- Identify the heaviest modules.
- Cross-reference against actual usage:
  - Is the icon library tree-shaken? (`import { Plus } from 'pkg'` vs `import * as Icons from 'pkg'`).
  - Are charts/markdown/code-editors lazy-loaded?
  - Are dev-only utilities (`@axe-core/react`) gated by `NODE_ENV`?
  - Any duplicate copies of `react`, `lodash`, etc.?

### 4. Runtime profiling (if a URL is available)

- React DevTools Profiler — record an interaction, identify components with high render time or render count.
- Chrome Performance — record, find long tasks (> 50ms).
- Lighthouse — diff scores from baseline.

### 5. Findings

```
# Performance Audit: <target>
Date: <today>

## Hot spots

### #1 [HIGH] OrdersTable re-renders 47x on every input keystroke
File: src/features/Orders/OrdersTable.tsx:34

The parent <OrdersPage> stores the search input in state and passes the filtered list down. Every keystroke triggers OrdersTable to re-filter and re-render all 1000 rows.

**Fix:**
- Debounce the filter to 150ms.
- Memoize the filtered list with `useMemo` keyed on `[orders, debouncedSearch]`.
- Virtualize the list with `@tanstack/react-virtual`.

Estimated reduction: ~40ms per keystroke → ~3ms.

### #2 [HIGH] @yourco/charts is in the initial bundle (240 KB gzip)
File: src/pages/Dashboard/Dashboard.tsx:12

The chart library is imported at the top of `Dashboard.tsx`, which is the landing page bundle.

**Fix:** Code-split the chart:
```tsx
const RevenueChart = lazy(() => import('./RevenueChart'));
```

Wrap in `<Suspense fallback={<ChartSkeleton />}>`.

Estimated bundle reduction: 240 KB → 0 KB (deferred).

### #3 [MEDIUM] Inline object passed to memo'd child
File: src/components/Toolbar/Toolbar.tsx:18

```tsx
<MemoIconButton style={{ marginInlineStart: 4 }} ... />
```

The inline object breaks `React.memo`. Either lift the style to a constant or use a className.

## Bundle summary

| Chunk | Size (gzip) | Notes |
| --- | --- | --- |
| index | 220 KB | Includes @yourco/charts (cuttable) |
| orders-route | 48 KB | OK |
| ... |  |  |

## Lighthouse delta (vs main)

| Metric | main | this branch | Δ |
| --- | --- | --- | --- |
| Performance | 86 | 79 | -7 |
| LCP | 1.8s | 2.3s | +0.5s |
| ...

## Quick wins (apply for ~50% of the gain)
1. Code-split @yourco/charts.
2. Debounce + memoize OrdersTable filter.
3. Lazy-load admin-only modules.
```

### 6. Apply (if asked)

Order quick wins by risk × value. Apply one at a time, measure between each.

### 7. Self-review

- [ ] Findings backed by trace or measurement, not vibes.
- [ ] Each finding includes an estimated impact.
- [ ] Risk noted for fixes that change behavior (e.g., debouncing).

## Common anti-patterns to look for

| Pattern | Why it's bad |
| --- | --- |
| `useEffect(() => setState(derived), [...])` | Re-render loop; derive in render instead |
| `useMemo` everywhere | Adds overhead without measurable benefit |
| Big providers wrapping the whole tree with a value that changes often | Every consumer re-renders |
| Anonymous functions as event handlers passed to `React.memo` children | Breaks memoization |
| Unconditional polyfill imports | Bundles bloat |
| Loading 200 emoji components for one emoji | Find a tree-shakable alternative |

## Related

- Rule: `.clinerules/09-performance-budgets.md`
- Skill: `skills/performance-optimizer/SKILL.md`
