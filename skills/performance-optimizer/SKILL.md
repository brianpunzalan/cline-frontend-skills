---
name: performance-optimizer
description: Diagnose and fix React performance issues — slow renders, bundle bloat, layout thrash.
when-to-use:
  - The user says "this is slow," "feels laggy," "bundle is too big."
  - /audit-performance is running.
  - Before a release, as part of pre-flight checks.
when-not-to-use:
  - Premature: no measurement yet. Always profile first.
related:
  rules: [09-performance-budgets, 01-react-conventions]
  workflows: [audit-performance]
  skills: []
---

# Performance Optimizer

## Overview

A measured, methodical approach to React performance. **No shotgun memoization** — always profile first, then fix the specific hotspot, then re-measure.

## Inputs

- **Target** — a component, page, or symptom.
- (Optional) **Profile artifacts** — Lighthouse run, React Profiler trace, bundle report.

## Outputs

A report:

```
# Perf Audit: <target>
## Hotspots (ranked by impact)
## Quick wins
## Deeper fixes
## Bundle delta after fixes
```

Plus, optionally, applied fixes if the user opts in.

## Runbook

### Step 1. Capture baseline

Before changing anything, capture:

- Lighthouse run (Performance + Best Practices).
- Bundle analyzer output (`pnpm analyze` or `npx rollup-plugin-visualizer`).
- React DevTools Profiler trace of the user-reported interaction.
- Chrome Performance trace if interaction is involved.

Without a baseline, "I made it faster" is unfalsifiable.

### Step 2. Classify the symptom

| User says | Investigate |
| --- | --- |
| Slow first paint | Initial bundle size; LCP image; render-blocking resources |
| Janky scroll | Long tasks; sticky positioning; large unvirtualized lists |
| Slow typing / input lag | Top-down re-renders; sync filters of big lists |
| Tab eats CPU | Subscriptions without cleanup; runaway effects |
| Slow tab switch (React tabs) | Component remount cost; missing key strategy |
| Memory growth | Refs to detached DOM; subscriptions; closure over large data |

### Step 3. Static analysis pass

Search the target for high-likelihood smells:

```
# Top-level work in render
\.sort\(|\.filter\(|\.map\(.+?\)\.length

# Index keys on dynamic lists
key=\{(?:i|index|idx)\}

# Inline objects passed to memo'd children
<Memo\w+.*?(?:style|sx|config)=\{\{

# Context value built in render
<.*?Provider\s+value=\{\{

# Effects with state setter and no condition
useEffect\([^,]*?set\w+

# Missing deps
useEffect\(.*?\),\s*\[\s*\]\)
```

For each match: confirm it's real (not a false positive) and assess impact.

### Step 4. React DevTools Profiler

Record an interaction. Look for:

- Components that render frequently but shouldn't.
- Components with high render time (> 16ms).
- "Why did this render?" — props changed, state changed, parent re-rendered, hooks changed.

Common findings and fixes:

| Finding | Fix |
| --- | --- |
| Whole tree renders on input | State lives too high; lift down |
| `<Provider value={{...}}>` triggers all consumers | Memoize the value, or split contexts |
| Large memo'd child re-renders due to inline callback | Wrap callback in `useCallback` (only if parent allows) |
| `useEffect` runs on every render | Missing or wrong deps |
| List of 1000 items re-renders all on selection | Virtualize + memo each row + stable callback |

### Step 5. Bundle analysis

Build with analyzer enabled. Look for:

| Symptom | Action |
| --- | --- |
| `lodash` whole bundle | Switch to `lodash-es` or specific imports |
| `moment` | Switch to `date-fns` or `Temporal` polyfill |
| Icon library bundled whole | Per-icon imports + tree-shaking flag |
| Charts in initial chunk | `lazy()` + `<Suspense>` |
| Multiple copies of React | Pin to one version; check peer deps |
| Polyfills shipped to modern browsers | `browserslist` tuning |
| Markdown / code highlighter in main | Lazy-load behind a route or modal |

### Step 6. Runtime profiling

For non-React perf issues:

- Chrome Performance — record a 5s slice of the slow interaction.
- Look for: long tasks (red bars > 50ms), layout/paint storms, GC pauses.
- Lighthouse trace — identifies main-thread work by category.

### Step 7. Common fixes (in increasing risk order)

#### 1. Lazy-load heavy components

```tsx
const RichEditor = lazy(() => import('./RichEditor'));
// ...
<Suspense fallback={<EditorSkeleton />}>
  {showEditor && <RichEditor />}
</Suspense>
```

#### 2. Code-split routes

```tsx
const OrdersPage = lazy(() => import('./OrdersPage'));
```

#### 3. Virtualize long lists

```tsx
import { useVirtualizer } from '@tanstack/react-virtual';

const virtualizer = useVirtualizer({
  count: rows.length,
  getScrollElement: () => parentRef.current,
  estimateSize: () => 40,
  overscan: 5,
});
```

#### 4. Memoize context value

```tsx
const value = useMemo(() => ({ user, login, logout }), [user, login, logout]);
return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
```

#### 5. Debounce input → state

```tsx
const [draft, setDraft] = useState('');
const debounced = useDeferredValue(draft);
// pass `debounced` to downstream filters
```

`useDeferredValue` is often a better tool than manual debounce inside React — it tracks priority.

#### 6. Stable callback refs

```tsx
const onSelect = useCallback((id: string) => {
  // ...
}, [/* deps */]);
```

Only when passed to a `React.memo`-wrapped child.

#### 7. Image / font perf

- `loading="lazy"` on below-the-fold images.
- `decoding="async"`.
- `width` and `height` to reserve space.
- `fetchpriority="high"` on the LCP image.
- Preconnect to font origins.

### Step 8. Re-measure

After each fix:

- Re-record the Profiler trace.
- Re-run Lighthouse.
- Re-analyze the bundle.

Quantify the win. "Reduced LCP from 2.6s to 1.8s" beats "should be faster now."

### Step 9. Report

```
# Perf Audit: OrdersPage

## Hotspots
1. **[HIGH] Initial bundle includes charting library (240 KB)**
   - Evidence: bundle analyzer screenshot
   - Fix: lazy-load RevenueChart
   - Estimated gain: -240 KB / -0.4s LCP on 4G
2. **[HIGH] OrdersTable re-renders 47x per keystroke**
   - Evidence: profiler trace
   - Fix: debounce filter; virtualize rows
   - Estimated gain: ~40ms → ~3ms per keystroke

## Quick wins (apply ≤30 min for ~50% of total gain)
- Lazy-load chart
- Add `loading="lazy"` to product images

## Deeper fixes
- Virtualize OrdersTable
- Memoize AuthProvider context value

## Recommendation
Apply quick wins first; re-measure; decide if deeper fixes are needed.
```

### Step 10. Apply (if user opts in)

Order by risk × value. Apply one at a time. Re-measure between.

## Anti-patterns

- **`useMemo`-ing everything.** Adds overhead and noise.
- **Wrapping every component in `React.memo`.** Breaks when props are unstable.
- **Premature virtualization.** < 50 rows usually doesn't need it.
- **Splitting routes that aren't bottlenecks.** Adds latency for no win.

## Templates

- `templates/perf-report.md.template`

## Examples

- `examples/before-after-orders-table.tsx`
- `examples/lazy-load-route.tsx`
- `examples/virtualized-list.tsx`

## Verification

- [ ] Findings backed by trace or measurement.
- [ ] Each fix has an estimated impact.
- [ ] Each fix re-measured after applying.
- [ ] No regressions in functionality (tests pass).
- [ ] Bundle delta reported.

## Extending

> **TODO(customize):** Wire your team's bundle-budget enforcer (size-limit, danger-bundle-budget) and document the CI workflow that runs it.
