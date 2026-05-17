# /migrate-component

Migrate a legacy component to the design system. The goal is **behavior preservation + token + a11y compliance**, not gold-plating.

## Inputs

- **Target file or component name**.
- (Optional) **Migration scope**: cosmetic-only, structural, full rewrite.

## Steps

### 1. Map the legacy component

Read the file end-to-end. Build a mental map:

| Aspect | Notes |
| --- | --- |
| Underlying HTML | `<div>`, `<button>`, `<a>`? |
| Props (public API) | List every prop and its type |
| State | Internal `useState` / `useReducer` / lifted |
| Side effects | `useEffect`, subscriptions, refs |
| Styling | Inline / CSS Modules / styled-components / Tailwind / etc. |
| Accessibility | Role, name, keyboard, focus |
| Tests | Coverage of variants and behaviors |
| Stories | Storybook coverage |

### 2. Match to DS

Cross-check against the DS catalog. Common outcomes:

- **A DS primitive exists** — replace at call sites. Delete the legacy. Update tests.
- **A DS primitive is close** — wrap the DS primitive; do not re-implement.
- **Nothing close** — refactor in place, keep API stable, swap internals.

Stop and ask if the right answer is unclear.

### 3. Migration plan

Before editing, post a short plan to the user:

```
Plan for migrating <OldComponent>:
1. Replace internal <div> markup with <Button> from @yourco/ui.
2. Map the legacy variants ('blue', 'gray') → DS variants ('primary', 'secondary').
3. Replace hard-coded colors with tokens.
4. Add aria-label support (currently relies on text only).
5. Update 12 call sites where this component is used.
6. Migrate tests to use semantic queries.

Behavioral changes:
- `loading` prop now disables the button (currently doesn't).
- `onClick` is no longer called when disabled (currently fires).

Risk: medium — 12 call sites. None of them rely on the changed behaviors.
```

Wait for confirmation before applying.

### 4. Execute in safe slices

For each slice:

1. Make the change.
2. Run typecheck for the changed file.
3. Run tests for the changed file.
4. Update call sites that broke.
5. Commit (the user may want to review per slice — ask preference).

Order of slices:

1. Visual tokens (hex → tokens). Lowest risk.
2. Semantic HTML. Medium risk — may affect tests.
3. Prop API. Highest risk — breaks call sites.

### 5. Behavior preservation

The hard part. Use one of these strategies:

- **Snapshot tests of the rendered DOM** before and after — should match.
- **Storybook visual regression** via Chromatic.
- **Side-by-side prop adapter** — keep the old name with a deprecation warning:

```tsx
export function LegacyButton({ blueText, /* ... */ }: LegacyButtonProps) {
  warnOnce('LegacyButton.blueText is deprecated. Use variant="primary" on Button instead.');
  return <Button variant={blueText ? 'primary' : 'secondary'} {...rest} />;
}
```

### 6. Call site updates

For each call site:

- Verify the behavior matches.
- Update the import path.
- Remove obsolete adapter props.
- Run the call site's tests.

### 7. Cleanup

- Delete the legacy file once all call sites are migrated.
- Remove deprecated adapter shims (after a buffer period the team agrees on).
- Update the migration tracker (if the team has one).

### 8. Self-review

- [ ] No hard-coded visual values remain.
- [ ] All call sites build and pass tests.
- [ ] A11y not worse than before (axe diff is non-positive).
- [ ] Storybook visual diff reviewed.
- [ ] Behavior changes documented in the PR.
- [ ] Migration notes added to `CHANGELOG.md` or `MIGRATION.md`.

## Variants

- `/migrate-component <File>` — auto-detects scope.
- `/migrate-component <File> --tokens-only` — phase 1 only.
- `/migrate-component <File> --a11y-only` — only fix accessibility.
- `/migrate-component <File> --replace-with <DSComponent>` — full replacement.

## Related

- Skill: `skills/design-system-migrator/SKILL.md`
- Workflow: `/audit-component`
