# /design-review

Run a pre-PR design review pass on the current branch. Surface issues a design system reviewer would flag, before they see the PR.

## Inputs

- (Optional) **Branch** — defaults to current.
- (Optional) **Compare against** — defaults to `main`.

## Steps

### 1. Identify changed UI files

```bash
git diff --name-only main...HEAD -- '*.tsx' '*.css' '*.module.css' '*.stories.tsx' '*.mdx'
```

### 2. For each changed component file

Run, in order:

1. `/audit-design-tokens <file>` — flag hard-coded values.
2. `/audit-accessibility <file>` — flag a11y issues.
3. `/audit-component <file>` — full compliance pass.

Aggregate findings.

### 3. Cross-cutting checks

#### Drift between code and Storybook
For each changed `*.tsx` that has a `.stories.tsx`:
- Did a prop change without `argTypes` updating?
- Did a variant get added without an `AllVariants` story including it?
- Did a state get added without a dedicated story?

#### Test coverage
For each changed component:
- Does a corresponding `.test.tsx` exist?
- Does the test cover the change?
- Does coverage on the file meet the floor?

#### Public API stability
For exported components:
- Did any prop change name or required-ness?
- If yes, is there a deprecation shim?
- Is there a `CHANGELOG.md` entry?

#### Visual regression
- Did the user run Chromatic / Playwright snapshots?
- Are there any new visual diffs that haven't been accepted?

#### Performance
- Did the bundle size change? By how much?
- Any new heavy dependencies introduced?

#### i18n
- Any bare English strings in new JSX?
- Any new `aria-label`, `title`, `placeholder` that aren't translated?

#### Story integrity
- Every changed component has up-to-date `Default`, `AllVariants`, `States` stories.

### 4. Report

```
# Design Review: <branch>
Compared to: main
Changed UI files: 8

## Blocking
- [src/components/Alert/Alert.tsx:34] Hard-coded #FFFAE6. Use var(--color-feedback-warning-bg).
- [src/components/Toolbar/Toolbar.tsx:18] IconButton missing aria-label.
- [src/features/Login/LoginForm.tsx:88] Form error not associated via aria-describedby.

## Should fix
- Button prop API changed (`isPrimary` → `variant`) but 3 call sites still use `isPrimary` (no deprecation shim).
- Toolbar.stories.tsx missing the new `compact` variant.

## Polish
- Card.module.css uses `padding-left` instead of logical `padding-inline-start`.
- Storybook missing `Loading` state for Banner.

## Bundle delta
- Initial bundle: +12 KB (added `@yourco/charts` to a non-lazy route).

## A11y delta
- 0 new violations.
- 2 existing violations resolved.

## Coverage delta
- Statements: 86.4% (no change).
- New code not yet covered: src/features/Login/LoginForm.tsx (37%).

## Recommendation
- Resolve blocking + should-fix before requesting review.
- Run /audit-component on each blocking file for concrete fixes.
- Consider adding a deprecation shim for `isPrimary`.

## Approving reviewers would also note
- The new `compact` Toolbar variant isn't documented in Storybook — adding the story makes the review trivial.
```

### 5. Operating mode

- Read-only.
- The user can follow up with `/fix-design-review-blockers` (not yet defined) or explicitly ask to fix items.

### 6. Self-review

- [ ] Findings have line numbers.
- [ ] Findings are categorized (Blocking / Should-fix / Polish).
- [ ] No false positives left unflagged.
- [ ] Bundle delta included if non-trivial.

## Customization

This workflow is opinionated. Teams can:

- Lower the bar (drop "Polish" findings).
- Raise the bar (require visual review on every PR).
- Add custom checks (e.g., "every new component must have an MDX doc page").

Update this workflow or fork it as `/design-review-strict`.

## Related

- All audit workflows.
- Rule: every file in `.clinerules/`.
