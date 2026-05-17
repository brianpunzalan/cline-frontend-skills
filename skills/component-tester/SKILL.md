---
name: component-tester
description: Write component tests with Vitest + React Testing Library using accessible queries and axe a11y assertions.
when-to-use:
  - A new component needs test coverage.
  - The /add-tests or /new-component workflow is running.
  - Behavior changes and existing tests need expansion.
when-not-to-use:
  - Pure-logic utility tests (no DOM) — use Vitest directly.
  - End-to-end user flows — use Playwright in the e2e/ directory.
related:
  rules: [07-testing-standards]
  workflows: [add-tests, new-component]
  skills: [component-creator, a11y-auditor]
---

# Component Tester

## Overview

Generates tests that assert **observable user behavior**, not implementation details. Tests are written using accessible queries (in the same priority order as `@testing-library/user-event` recommends), with `userEvent` v14 for interactions and `vitest-axe` for a11y assertions.

A test should read like a user story:

> "When a user clicks Save, the form submits and a success toast appears."

If your test reads like a developer reciting state field names, rewrite.

## Inputs

- Path to the component or component source.
- (Optional) Behaviors to cover (defaults to: render, each variant, each interaction, each state, a11y).

## Outputs

A `<Component>.test.tsx` file co-located with the component.

## Runbook

### Step 1. Inventory the surface area

From the component:

- Public props.
- Variants and sizes.
- States (default, hover, focus, disabled, loading, error, empty).
- Interactions (click, keyboard, drag, type, paste, focus, blur).
- Accessible name source for the root.
- ARIA states (`aria-expanded`, `aria-selected`, `aria-disabled`).

### Step 2. Choose query strategy

| Element | Query |
| --- | --- |
| Button / link / form control | `getByRole(<role>, { name: <text> })` |
| Form input | `getByLabelText(<label>)` |
| Heading | `getByRole('heading', { name: <text> })` |
| Image | `getByAltText(<alt>)` or `getByRole('img', { name: ... })` |
| Region with aria-label | `getByRole('region', { name: <label> })` |
| Last resort | `getByTestId` — and add a comment explaining why |

### Step 3. Write the test file

Structure with nested `describe` blocks reflecting the subject:

```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { axe } from 'vitest-axe';
import { describe, expect, it, vi } from 'vitest';
import { Button } from './Button';

describe('Button', () => {
  describe('rendering', () => { /* ... */ });
  describe('variants', () => { /* ... */ });
  describe('interactions', () => { /* ... */ });
  describe('states', () => { /* ... */ });
  describe('accessibility', () => { /* ... */ });
});
```

### Step 4. Cover each axis

#### Rendering

- Renders with the minimum required props.
- Forwards `className` to root.
- Forwards `ref` (if `forwardRef` is used).
- Renders children where children are part of the API.

#### Variants and sizes

```tsx
it.each(['primary','secondary','ghost','danger'] as const)(
  'renders with the %s variant',
  (variant) => {
    render(<Button variant={variant}>Save</Button>);
    expect(screen.getByRole('button', { name: 'Save' })).toBeInTheDocument();
  }
);
```

Add a class-presence assertion if visual variants are class-driven:

```tsx
expect(screen.getByRole('button')).toHaveClass(/variant-primary/);
```

#### Interactions

```tsx
it('calls onClick on mouse click', async () => {
  const onClick = vi.fn();
  const user = userEvent.setup();
  render(<Button onClick={onClick}>Save</Button>);
  await user.click(screen.getByRole('button', { name: 'Save' }));
  expect(onClick).toHaveBeenCalledOnce();
});

it('calls onClick on Enter key', async () => {
  const onClick = vi.fn();
  const user = userEvent.setup();
  render(<Button onClick={onClick}>Save</Button>);
  await user.tab();
  await user.keyboard('{Enter}');
  expect(onClick).toHaveBeenCalledOnce();
});

it('calls onClick on Space key', async () => {
  const onClick = vi.fn();
  const user = userEvent.setup();
  render(<Button onClick={onClick}>Save</Button>);
  await user.tab();
  await user.keyboard(' ');
  expect(onClick).toHaveBeenCalledOnce();
});
```

#### States

```tsx
it('does not call onClick when disabled', async () => {
  const onClick = vi.fn();
  const user = userEvent.setup();
  render(<Button onClick={onClick} disabled>Save</Button>);
  await user.click(screen.getByRole('button', { name: 'Save' }));
  expect(onClick).not.toHaveBeenCalled();
});

it('reflects loading state via aria-busy', () => {
  render(<Button isLoading>Save</Button>);
  expect(screen.getByRole('button', { name: /save/i })).toHaveAttribute('aria-busy', 'true');
});
```

#### Accessibility

```tsx
it('passes axe a11y audit', async () => {
  const { container } = render(<Button>Save</Button>);
  expect(await axe(container)).toHaveNoViolations();
});

it('passes axe audit in disabled state', async () => {
  const { container } = render(<Button disabled>Save</Button>);
  expect(await axe(container)).toHaveNoViolations();
});
```

### Step 5. For compound components

Add tests for:

- Sub-components throw if used outside the Provider.
- Roving tabindex: Tab enters the widget once.
- Arrow keys navigate between sub-items.
- Home / End jump to first / last.
- Activating an item updates the active state (controlled and uncontrolled).

### Step 6. For forms

Add tests for:

- Validation errors render after blur (or on submit, per mode).
- `aria-invalid` is set when an error is showing.
- `aria-describedby` connects to both hint and error.
- Submit is blocked while submitting.
- Server errors map to fields.
- Pressing Enter from any input submits.

### Step 7. Mocks

- **Network** — MSW. Define handlers per test file.
- **Date / time** — `vi.useFakeTimers({ now: new Date('2024-01-01T00:00:00Z') })` + `vi.useRealTimers()` in `afterEach`.
- **Random** — stub via `vi.spyOn(Math, 'random')`.
- **Browser APIs not in jsdom** — use happy-dom or polyfill explicitly (e.g., `ResizeObserver`).

### Step 8. Render helpers

If the component requires providers (theme, router, query), create a `renderWithProviders`:

```tsx
function renderWithProviders(ui: React.ReactElement, opts?: { route?: string }) {
  return render(
    <ThemeProvider theme="light">
      <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
        <MemoryRouter initialEntries={[opts?.route ?? '/']}>{ui}</MemoryRouter>
      </QueryClientProvider>
    </ThemeProvider>
  );
}
```

Co-locate in `src/test/render.tsx` or similar.

### Step 9. Verify

```bash
pnpm test src/components/<Name> --run
pnpm test:coverage src/components/<Name>
```

Coverage target per `.clinerules/07-testing-standards.md`.

## Patterns

### Pattern: Async assertions

```tsx
// ✅
expect(await screen.findByText(/saved/i)).toBeInTheDocument();

// ❌ — race condition
expect(screen.getByText(/saved/i)).toBeInTheDocument();
```

### Pattern: Asserting absence

```tsx
expect(screen.queryByRole('alert')).not.toBeInTheDocument();

// To wait for disappearance:
await waitForElementToBeRemoved(() => screen.queryByText(/loading/i));
```

### Pattern: Multiple matches

```tsx
const items = screen.getAllByRole('listitem');
expect(items).toHaveLength(3);
```

### Pattern: Within a region

```tsx
const dialog = screen.getByRole('dialog');
const submit = within(dialog).getByRole('button', { name: /confirm/i });
```

## Anti-patterns

- `getByTestId` when a semantic query exists.
- Assertions on CSS values (`expect(el).toHaveStyle({ color: '#fff' })` — class-presence or role-state is better).
- `expect(component.state).toEqual(...)` — RTL doesn't expose state. If you needed this, the test is at the wrong layer.
- Tests that test the test library itself.
- `fireEvent` over `userEvent` — `fireEvent` doesn't simulate full user interactions (no hover, no focus side effects).

## Templates

- `templates/component.test.tsx.template`
- `templates/compound-component.test.tsx.template`
- `templates/form.test.tsx.template`

## Examples

- `examples/Button.test.tsx`
- `examples/Tabs.test.tsx`
- `examples/LoginForm.test.tsx`

## Verification

- [ ] Every assertion uses a semantic query (or `data-testid` is justified).
- [ ] Each interaction tested via both mouse and keyboard where applicable.
- [ ] `axe` audit covers every distinct visual state.
- [ ] Async assertions awaited.
- [ ] No `screen.debug()` left in code.
- [ ] Tests pass deterministically (run 5x; no flakes).

## Extending

> **TODO(customize):** Add house-specific assertions:
> - Telemetry events fired on click.
> - Analytics calls de-bounced.
> Add helper matchers in `src/test/matchers.ts` and document here.
