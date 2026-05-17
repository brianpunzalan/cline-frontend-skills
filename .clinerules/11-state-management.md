# State Management

## State taxonomy

Before reaching for a library, classify what you're managing:

| Kind | Examples | Where it lives |
| --- | --- | --- |
| **UI-local** | open/closed, focused, hovered, input draft | `useState` in the component |
| **UI-shared** | wizard step, multi-step form data | Lift to nearest common ancestor, then Context |
| **URL-driven** | filter, sort, search query, current tab | `useSearchParams` from router |
| **Server cache** | user profile, list of orders, settings | TanStack Query / SWR / RTK Query |
| **Form** | form values, validation, dirty state | React Hook Form (controlled by inputs) |
| **App-global, client-only** | theme, feature flags, current user | Zustand store |
| **Cross-tab** | session, auth, persisted settings | `BroadcastChannel` + Zustand persistence |

The mistake is using the wrong tool — putting server data in Zustand (now you write your own cache invalidation), or putting UI state in Redux (overhead with no benefit).

## Decision rules

Before adding state, ask in order:

1. **Can it be derived?** If you can compute it from props/state you already have, derive — don't store.
2. **Can it live in the URL?** Filters, sort, tabs, pagination almost always belong there (back/forward, sharing, bookmarks).
3. **Is it server data?** Use TanStack Query. Do not duplicate it into Zustand.
4. **Is it form data?** Use React Hook Form. Do not duplicate into local state.
5. **Is it just for one component?** `useState`.
6. **Shared across siblings?** Lift, then Context.
7. **Global, client-only?** Zustand.

## TanStack Query patterns

- Query keys are tuples: `['orders', { status: 'open', page }]`. Stable, serializable.
- `staleTime` aggressively (5+ minutes) — cuts refetches.
- Use `useSuspenseQuery` with Suspense boundaries for cleaner loading UX.
- Mutations call `queryClient.invalidateQueries({ queryKey: ['orders'] })` on success.
- Optimistic updates via `onMutate` + `onError` rollback.

```ts
const orderQuery = useQuery({
  queryKey: ['order', orderId],
  queryFn: () => api.getOrder(orderId),
  staleTime: 5 * 60 * 1000,
});
```

## Zustand patterns

Use Zustand only for client-only state that crosses route or layout boundaries.

```ts
import { create } from 'zustand';
import { persist } from 'zustand/middleware';

type Settings = { theme: 'light' | 'dark'; sidebar: 'expanded' | 'collapsed' };

export const useSettings = create<Settings & {
  setTheme(theme: Settings['theme']): void;
  toggleSidebar(): void;
}>()(
  persist(
    (set) => ({
      theme: 'light',
      sidebar: 'expanded',
      setTheme: (theme) => set({ theme }),
      toggleSidebar: () => set((s) => ({ sidebar: s.sidebar === 'expanded' ? 'collapsed' : 'expanded' })),
    }),
    { name: 'yourco.settings' },
  ),
);
```

Rules:
- One store per concern, not one mega-store.
- Selectors at the call site: `useSettings((s) => s.theme)` — not `useSettings()` then destructure (re-renders on any change).
- Don't put functions in state — they live alongside.

## Context patterns

Context is for **dependency injection**, not state management. Use it when:

- A subtree needs access to a value that's expensive to thread through props.
- The value changes rarely (theme, locale, user, feature flags).

Avoid putting **rapidly changing** values in Context — every consumer re-renders. If a context's value changes on every keystroke, split it into "stable" and "mutable" contexts, or move to Zustand.

```tsx
// Stable + mutable split
const ThemeContext = createContext<Theme>(defaultTheme);
const ThemeUpdateContext = createContext<(t: Theme) => void>(() => {});
```

## Reducers — when

`useReducer` over `useState` when:

- State has 3+ fields that change together.
- The same action updates multiple fields atomically.
- The next state depends on the previous state in non-trivial ways.

Type the reducer with discriminated unions:

```ts
type Action =
  | { type: 'open' }
  | { type: 'close' }
  | { type: 'select'; id: string };
```

## Forms — React Hook Form

- Use `useForm` from RHF.
- Schema validation with **Zod** (`@hookform/resolvers/zod`).
- One source of truth: RHF holds form state; do not mirror into `useState`.
- Use `<Controller>` only for non-native inputs (Combobox, DatePicker). Native inputs use `register`.

```tsx
const schema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
});
type FormValues = z.infer<typeof schema>;

const { register, handleSubmit, formState: { errors, isSubmitting } } = useForm<FormValues>({
  resolver: zodResolver(schema),
});
```

## Authoring custom hooks

A hook is the right abstraction when:

- Two or more components share **stateful** logic.
- The logic includes effects, refs, or subscriptions.

A hook is **not** the right abstraction when:

- The logic is pure — make it a function.
- It's only used once — inline it.

Hook return shape:

- Two-value tuple for clear `[value, setter]` symmetry.
- Object for 3+ values (named fields beat tuple positions).
- Document the shape with TypeScript and a JSDoc example.

## State persistence

- `localStorage` for non-sensitive, opt-in (theme, sidebar).
- `sessionStorage` for tab-scoped.
- `IndexedDB` for large data (drafts, cached lists).
- **Never** for tokens, PII — server session only.

## Forbidden

- Redux without measured justification (Zustand or RTK Query usually suffice).
- Storing server response data in component state without a cache.
- Reading `useState` and forgetting to use the setter — use `useRef` if the value never re-renders.
- Mutating state directly (`array.push`, `obj.foo = bar`) — even with TS, React relies on referential change.
- Calling state setters in render — infinite loop.
