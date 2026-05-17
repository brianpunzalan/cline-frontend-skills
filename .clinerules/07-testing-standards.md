# Testing Standards

## Testing pyramid for UI

```
        ┌────────────┐
        │  E2E (5%)  │   Playwright — critical user journeys only
        ├────────────┤
        │ Visual (10%) │ Chromatic / Playwright screenshots — per-component
        ├──────────────┤
        │ Integration (35%) │ RTL — feature flows, multiple components
        ├──────────────────┤
        │   Unit (50%)      │ RTL + Vitest — single component behavior
        └────────────────────┘
```

## Tooling defaults

| Layer | Tool |
| --- | --- |
| Test runner | Vitest |
| DOM library | jsdom or happy-dom |
| Component rendering | `@testing-library/react` |
| User events | `@testing-library/user-event` v14 |
| Assertions | Vitest `expect` + `@testing-library/jest-dom` matchers |
| A11y | `vitest-axe` (or `jest-axe`) |
| Mock data | MSW (Mock Service Worker) |
| Visual regression | Chromatic (via Storybook) or Playwright snapshots |
| E2E | Playwright |

## File location

- `Component.test.tsx` co-located with `Component.tsx`.
- Integration tests for a feature live in `src/features/<feature>/__tests__/`.
- E2E tests in `e2e/` at the repo root.

## Naming

```tsx
describe('Button', () => {
  describe('when variant is primary', () => {
    it('renders with the primary background token', () => {});
    it('calls onClick when activated via mouse', () => {});
    it('calls onClick when activated via Enter key', () => {});
    it('does not call onClick when disabled', () => {});
  });
});
```

- `describe` blocks describe the **subject** and **condition**.
- `it` blocks describe **observable behavior**, not implementation.
- Avoid testing internal state — test what the user sees and does.

## Query priority (React Testing Library)

Use the most accessible query that works. The order is the same order an assistive-tech user would discover the element:

1. `getByRole` *(preferred — verifies a11y at the same time)*
2. `getByLabelText` (form inputs)
3. `getByPlaceholderText`
4. `getByText` (for non-interactive content)
5. `getByDisplayValue`
6. `getByAltText` (images)
7. `getByTitle`
8. `getByTestId` *(escape hatch — only when no semantic anchor exists)*

```tsx
// ✅
const button = screen.getByRole('button', { name: /save/i });

// ❌
const button = screen.getByTestId('save-button');
```

## What to test

For every component:

1. **Renders without error** with default props.
2. **Each variant** produces the documented visual change (assert by role/class).
3. **Each interactive affordance** works via:
   - Mouse (`userEvent.click`)
   - Keyboard (`userEvent.keyboard('{Enter}')`)
4. **Each state** (loading, error, empty, disabled, success) is reachable and announced.
5. **A11y** — `expect(await axe(container)).toHaveNoViolations()`.
6. **Edge cases**: empty children, very long text, RTL, missing optional props.

## Test template

```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { axe } from 'vitest-axe';
import { Button } from './Button';

describe('Button', () => {
  it('renders as a button with the accessible name from children', () => {
    render(<Button>Save</Button>);
    expect(screen.getByRole('button', { name: 'Save' })).toBeInTheDocument();
  });

  it('calls onClick when activated', async () => {
    const onClick = vi.fn();
    const user = userEvent.setup();
    render(<Button onClick={onClick}>Save</Button>);

    await user.click(screen.getByRole('button', { name: 'Save' }));
    expect(onClick).toHaveBeenCalledOnce();
  });

  it('is keyboard activatable via Enter', async () => {
    const onClick = vi.fn();
    const user = userEvent.setup();
    render(<Button onClick={onClick}>Save</Button>);

    await user.tab();
    expect(screen.getByRole('button', { name: 'Save' })).toHaveFocus();
    await user.keyboard('{Enter}');
    expect(onClick).toHaveBeenCalledOnce();
  });

  it('blocks activation when disabled', async () => {
    const onClick = vi.fn();
    const user = userEvent.setup();
    render(<Button onClick={onClick} disabled>Save</Button>);
    await user.click(screen.getByRole('button', { name: 'Save' }));
    expect(onClick).not.toHaveBeenCalled();
  });

  it('passes axe a11y audit', async () => {
    const { container } = render(<Button>Save</Button>);
    expect(await axe(container)).toHaveNoViolations();
  });
});
```

## What NOT to test

- Implementation details (state variable names, internal helper functions).
- Library-internal behavior (router, form library — assume they work).
- CSS values directly (assert via class names or role state, not computed style).
- Generated IDs (use `expect.stringMatching` if you must).

## Mocking

- **MSW** for any network request. Don't mock `fetch` directly.
- **Vi mocks** for module boundaries — and always restore in `afterEach`.
- **Date/Time** — mock with `vi.useFakeTimers({ now: new Date('2024-01-01') })`.
- **Random** — seed or stub.

## Snapshot tests

- **Inline snapshots only** for short outputs (`toMatchInlineSnapshot()`).
- **Visual snapshots** belong in Storybook + Chromatic, not Vitest.
- Big serialized DOM snapshots are anti-patterns — they review-rubber-stamp regressions.

## Async assertions

Always `await` async queries:

```tsx
// ✅
expect(await screen.findByText('Saved')).toBeInTheDocument();

// ❌ — race condition
expect(screen.getByText('Saved')).toBeInTheDocument();
```

Use `waitFor` only when no specific `find*` query fits.

## Coverage

- Branches ≥ 80%
- Statements ≥ 85%
- Lines ≥ 85%
- New code in a PR: 100% statement coverage (excluding type-only files).

Coverage is a *floor*, not a ceiling — high coverage with poor assertions is worse than low coverage with good assertions.

## Forbidden

- `screen.debug()` left in committed tests.
- `xit`/`xdescribe`/`it.skip` without a TODO and an owner.
- `setTimeout` to "wait for state to settle" — use `findBy*` or `waitFor`.
- `getByTestId` when a semantic query exists.
- Mocking React internals.
