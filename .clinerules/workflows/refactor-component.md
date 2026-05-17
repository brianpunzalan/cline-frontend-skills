# /refactor-component

Apply design-system patterns to an existing component without changing its behavior.

## Inputs

- **Target** — path or name.
- (Optional) **Focus** — one of: `props`, `state`, `styling`, `a11y`, `tests`, `composition`, or `all`.

## Steps

### 1. Capture the current behavior

Before changing anything, list:

- Every prop in the public API.
- Every observable side effect (network call, navigation, focus, toast).
- Every visual state.

This is the **contract** to preserve.

### 2. Plan refactors by focus area

#### Props
- Tighten types (no `any`, intersect with HTML attributes, discriminated unions for mutually exclusive modes).
- Remove dead props (search the codebase for usages).
- Rename for consistency (`isPrimary` → `variant="primary"`).
- Provide deprecation shims for renamed props:
  ```tsx
  function Button({ isPrimary, variant, ...rest }: ButtonProps) {
    const effectiveVariant = variant ?? (isPrimary ? 'primary' : 'secondary');
    if (isPrimary !== undefined) warnOnce('`isPrimary` is deprecated; use `variant="primary"`.');
    // ...
  }
  ```

#### State
- Identify state that should be derived (compute from existing inputs).
- Lift state down (move from parent into the leaf that owns it).
- Replace `useEffect(() => setX(derived))` with computed values.
- Consolidate related `useState` into a `useReducer` when ≥ 3 fields move together.

#### Styling
- Replace inline `style` with classes from CSS Modules.
- Replace hard-coded values with tokens.
- Replace string concatenation with `clsx`.
- Switch to logical CSS properties.

#### A11y
- Replace `<div onClick>` with `<button>`.
- Add `aria-label` to icon-only triggers.
- Add `aria-expanded`, `aria-controls`, etc. for disclosures.
- Remove `outline: none` without a visible replacement.

#### Composition
- Replace prop explosion with compound components or slots.
- Replace `renderFoo` props with `children` or compound parts.
- Extract custom hooks for shared stateful logic.

### 3. Behavior preservation

For each change:

- Snapshot the rendered DOM before; assert equality after.
- Run all tests; expand coverage if any path was untested.
- Visual diff via Chromatic or screenshot before/after.

### 4. Execute in slices

Order from lowest to highest risk:

1. Token replacements (mechanical).
2. Type tightening (compile-time only).
3. Class composition (cosmetic).
4. A11y attribute additions (additive).
5. Internal state location changes (verify identical behavior).
6. Prop API renames (call-site updates required).

Pause after each slice for tests + typecheck + visual review.

### 5. Update call sites

For any breaking prop change, update every call site **in the same commit**. Use grep to find them:

```bash
grep -rn "<Button " src/ | grep -v test | grep -v stories
```

### 6. Update stories and tests

Whenever the prop API or visual state changes:

- Update `argTypes` in stories.
- Update `args` defaults.
- Update tests that hard-code prop values.

### 7. Self-review

- [ ] Public API behavior unchanged (or deprecated path documented).
- [ ] No new hard-coded design values.
- [ ] All call sites compile and tests pass.
- [ ] A11y not worse (axe diff).
- [ ] Visual diff reviewed.
- [ ] PR description lists each behavior change.

## Patterns to apply

See `.clinerules/05-component-patterns.md`. The most common refactors:

- Boolean explosion → single `variant` prop with union.
- `style` prop for color/space → CSS Module class + token.
- Direct DOM access → `ref` + `useEffect`.
- Deep prop drilling → Context.
- `cloneElement` injection → Context or compound pattern.
- Render props for behavior → custom hook.

## Related

- Rule: all 13.
- Workflow: `/audit-component` first, then `/refactor-component`.
- Skill: `skills/component-creator/SKILL.md`, `skills/design-system-migrator/SKILL.md`.
