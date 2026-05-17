# /new-page

Scaffold a route-level page with layout, data loading, error/loading boundaries, and metadata.

## Inputs

- **Page name** — `OrderDetailPage`, `AccountSettingsPage`.
- **Route** — `/orders/:id`, `/account/settings`.
- **Data needs** — what server data does it load (or "static").
- **Layout** — does it nest inside an existing layout?

## Steps

### 1. Detect router

Read `package.json` to identify:
- React Router (v6+) — `<Route>` + loaders or hooks.
- Next.js App Router — `app/<path>/page.tsx` + `loading.tsx` + `error.tsx`.
- Remix — `app/routes/<path>.tsx`.
- TanStack Router — file-based or code-defined.

Adapt the scaffold to the detected router. **Do not assume** — ask if it's ambiguous.

### 2. Files

For **Next.js App Router**:
```
app/<path>/
├── page.tsx           # server component (default) or "use client"
├── loading.tsx        # suspense fallback
├── error.tsx          # error boundary
├── not-found.tsx      # 404 (when applicable)
├── layout.tsx         # only if introducing a new nested layout
└── _components/       # private components for this route
```

For **React Router**:
```
src/pages/<Name>/
├── index.ts
├── <Name>Page.tsx
├── <Name>Page.test.tsx
└── _components/
```

### 3. Page structure

```tsx
export default function OrderDetailPage() {
  const { id } = useParams<{ id: string }>();
  const order = useSuspenseQuery({
    queryKey: ['order', id],
    queryFn: () => api.getOrder(id!),
  });

  return (
    <PageLayout>
      <PageLayout.Header>
        <Breadcrumbs>
          <Breadcrumbs.Item href="/orders">Orders</Breadcrumbs.Item>
          <Breadcrumbs.Item current>{order.data.number}</Breadcrumbs.Item>
        </Breadcrumbs>
        <Heading level={1}>{order.data.number}</Heading>
      </PageLayout.Header>
      <PageLayout.Body>
        <OrderSummary order={order.data} />
        <OrderItems items={order.data.items} />
        <OrderActivity activities={order.data.activities} />
      </PageLayout.Body>
    </PageLayout>
  );
}
```

### 4. Boundaries

- **Suspense** with a DS skeleton — `<OrderDetailSkeleton />`. Shape matches the loaded UI.
- **ErrorBoundary** — `<ErrorState />` with a retry button and a support link. Different copy for 404 vs 500.
- **Empty state** — `<EmptyState />` with primary CTA.

### 5. Metadata

| Framework | API |
| --- | --- |
| Next.js | `export const metadata = { title: '...', description: '...' }` |
| React Router | `<Helmet>` (or `react-router`'s `<title>`) |
| Remix | `export function meta({ data }) { return [{ title: '...' }] }` |

Pull `title` and `description` from the resource where applicable.

### 6. Tests

- Route renders for happy path.
- Suspense fallback visible while data loads.
- Error boundary catches failures.
- Empty state for missing data.
- A11y: H1 present, breadcrumb correct, focus management on route change.

### 7. Storybook

Pages typically don't live in Storybook (too much router/data coupling). Instead, story the **layout chunks** individually — `OrderSummary`, `OrderItems`.

### 8. Self-review

- [ ] One `<h1>` per page.
- [ ] Page title set via metadata API.
- [ ] Suspense boundary with skeleton.
- [ ] Error boundary with retry.
- [ ] Loading + error + empty + success states all reachable.
- [ ] Route announces to assistive tech on navigation (router primitive usually handles this).
- [ ] Document title updates when data loads.

## Related

- Rule: `.clinerules/11-state-management.md` (server cache)
- Skill: `skills/component-creator/SKILL.md`
