import { lazy, Suspense } from 'react';
// import { PageSkeleton } from '@yourco/ui';

// Before: chart library bundled into the initial route
// import { RevenueChart } from './RevenueChart';

// After: lazy-load behind Suspense
const RevenueChart = lazy(() => import('./RevenueChart'));

export function DashboardPage() {
  return (
    <main>
      <h1>Dashboard</h1>

      {/* Above-the-fold content renders synchronously */}
      <KPISummary />

      {/* Below-the-fold heavy chart loads in parallel with idle browser */}
      <Suspense fallback={<div role="status" aria-live="polite">Loading chart…</div>}>
        <RevenueChart />
      </Suspense>
    </main>
  );
}

function KPISummary() {
  return <section aria-label="Key metrics">…</section>;
}

/*
 * Before / after (gzipped sizes from rollup-plugin-visualizer):
 *
 *   index.js                 220 KB   →    62 KB
 *   dashboard-revenue.js     (—)      →   158 KB (lazy)
 *
 * LCP on slow 4G:
 *   2.4s  →  1.6s
 *
 * Why this works:
 *   - Initial bundle no longer ships the chart library.
 *   - Chart code loads only when the route renders, in parallel with the user reading the KPIs.
 *   - The Suspense boundary keeps the rest of the page interactive while the chunk fetches.
 *
 * Caveats:
 *   - Don't lazy-load above-the-fold content — the loading state shows on first paint.
 *   - Add `<link rel="modulepreload" href="/dashboard-revenue.js">` if you want the chunk to start fetching before render.
 */
