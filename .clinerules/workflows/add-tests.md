# /add-tests

Add or backfill RTL + Vitest coverage for a component to the standard described in `.clinerules/07-testing-standards.md`.

## Inputs

- **Component path or name**.
- (Optional) **Coverage scope** — `core` (default), `exhaustive`, or specific behaviors.

## Steps

### 1. Read the component

Identify:
- Every prop and the visible effect of changing it.
- Every interactive affordance (`onClick`, `onChange`, keyboard).
- Every state the component can be in (default, hovered, focused, disabled, loading, error, empty).
- Every accessibility guarantee (role, name, keyboard).

### 2. Detect existing tests

If `<Component>.test.tsx` exists, augment. Identify what's missing.

### 3. Generate

```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { axe } from 'vitest-axe';
import { describe, expect, it, vi } from 'vitest';
import { Button } from './Button';

describe('Button', () => {
  describe('rendering', () => {
    it('renders with the accessible name from children', () => {
      render(<Button>Save</Button>);
      expect(screen.getByRole('button', { name: 'Save' })).toBeInTheDocument();
    });

    it('forwards className to the root element', () => {
      render(<Button className="extra">Save</Button>);
      expect(screen.getByRole('button', { name: 'Save' })).toHaveClass('extra');
    });

    it('forwards ref to the underlying button', () => {
      const ref = { current: null as HTMLButtonElement | null };
      render(<Button ref={ref}>Save</Button>);
      expect(ref.current).toBeInstanceOf(HTMLButtonElement);
    });
  });

  describe('variants', () => {
    it.each([
      ['primary', /primary/],
      ['secondary', /secondary/],
      ['ghost', /ghost/],
      ['danger', /danger/],
    ] as const)('renders with the %s variant class', (variant, classRegex) => {
      render(<Button variant={variant}>Save</Button>);
      expect(screen.getByRole('button', { name: 'Save' }).className).toMatch(classRegex);
    });
  });

  describe('interactions', () => {
    it('calls onClick when activated via mouse', async () => {
      const onClick = vi.fn();
      const user = userEvent.setup();
      render(<Button onClick={onClick}>Save</Button>);
      await user.click(screen.getByRole('button', { name: 'Save' }));
      expect(onClick).toHaveBeenCalledOnce();
    });

    it('calls onClick when activated via Enter', async () => {
      const onClick = vi.fn();
      const user = userEvent.setup();
      render(<Button onClick={onClick}>Save</Button>);
      await user.tab();
      await user.keyboard('{Enter}');
      expect(onClick).toHaveBeenCalledOnce();
    });

    it('calls onClick when activated via Space', async () => {
      const onClick = vi.fn();
      const user = userEvent.setup();
      render(<Button onClick={onClick}>Save</Button>);
      await user.tab();
      await user.keyboard(' ');
      expect(onClick).toHaveBeenCalledOnce();
    });
  });

  describe('disabled state', () => {
    it('renders aria-disabled when disabled', () => {
      render(<Button disabled>Save</Button>);
      expect(screen.getByRole('button', { name: 'Save' })).toBeDisabled();
    });

    it('does not call onClick when disabled', async () => {
      const onClick = vi.fn();
      const user = userEvent.setup();
      render(<Button onClick={onClick} disabled>Save</Button>);
      await user.click(screen.getByRole('button', { name: 'Save' }));
      expect(onClick).not.toHaveBeenCalled();
    });
  });

  describe('loading state', () => {
    it('shows a loading indicator and disables interaction', async () => {
      const onClick = vi.fn();
      const user = userEvent.setup();
      render(<Button isLoading onClick={onClick}>Save</Button>);
      expect(screen.getByRole('button', { name: /save/i })).toHaveAttribute('aria-busy', 'true');
      await user.click(screen.getByRole('button'));
      expect(onClick).not.toHaveBeenCalled();
    });
  });

  describe('accessibility', () => {
    it('passes axe audit with default props', async () => {
      const { container } = render(<Button>Save</Button>);
      expect(await axe(container)).toHaveNoViolations();
    });

    it('passes axe audit when disabled', async () => {
      const { container } = render(<Button disabled>Save</Button>);
      expect(await axe(container)).toHaveNoViolations();
    });
  });
});
```

### 4. Coverage gates

- Each variant covered by `it.each`.
- Each interaction (mouse + keyboard) for each handler prop.
- Each state has a dedicated test and asserts both visual and behavioral effects.
- Each accessibility contract has an axe assertion.
- Ref forwarding tested if `forwardRef` is used.

### 5. Mocks and helpers

- MSW for any network calls.
- Mock dates/random with `vi.useFakeTimers({ now: new Date(...) })`.
- A reusable `renderWithTheme` helper when components depend on the DS provider.

### 6. Async hygiene

- Always `await user.click(...)`.
- Use `findBy*` for content that appears after async work.
- No `setTimeout` in tests.

### 7. Verify

- `pnpm test src/components/<Name>` passes.
- Coverage delta meets the project floor.
- `pnpm test --reporter=verbose` to spot flakes.

### 8. Self-review

- [ ] Each test asserts behavior, not implementation.
- [ ] No `getByTestId` where a semantic query exists.
- [ ] No reliance on `data-testid` set inside the component.
- [ ] All async assertions awaited.
- [ ] `axe` assertion covers each visually distinct state.
- [ ] No `screen.debug()`, `xit`, `it.only`.

## Related

- Rule: `.clinerules/07-testing-standards.md`
- Skill: `skills/component-tester/SKILL.md`
- Template: `templates/component.test.tsx.template`
