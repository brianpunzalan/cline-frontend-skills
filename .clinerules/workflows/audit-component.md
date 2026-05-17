# /audit-component

Run a multi-axis compliance audit on a component and produce a report with concrete fixes.

## Inputs

- **Component path** or **name** — `src/components/Button/Button.tsx` or `Button`.

## Audit dimensions

For each, produce a section with **Pass / Warn / Fail** + evidence + suggested fix.

### A. Design tokens (rule: `04-design-tokens.md`)
- Grep for hex colors (`#[0-9a-f]`), `rgb(`, `rgba(`, `hsl(`.
- Grep for raw pixel padding/margin/gap (`\d+px` outside of `1px` border).
- Grep for hard-coded radii, shadows, durations, easings, z-index.
- Cross-reference against the token list — propose the matching token for each finding.

### B. TypeScript (rule: `02-typescript-conventions.md`)
- Any `any`? Any non-justified `as`? Any `@ts-ignore`?
- Are props intersected with the underlying HTML element's attributes?
- Are mutually-exclusive prop combos modeled with discriminated unions?
- Is the prop type exported for consumers?
- Is JSDoc present on the public API?

### C. React conventions (rule: `01-react-conventions.md`)
- Function component? Forwarded ref where appropriate?
- Effects: one concern each. Stale closures? Exhaustive deps?
- Memoization justified? (Profiler-evidence OR consumed in a memo'd child)
- State at the right level (not too high, not too low)?

### D. Accessibility (rule: `03-accessibility-wcag.md`)
- Semantic HTML for interactive elements?
- Accessible name source for every focusable element?
- Keyboard interactions for the role (Space/Enter, Esc, Arrows where appropriate)?
- Focus visible? Focus management on open/close?
- Color used alone? Contrast?
- `axe` audit: run mentally based on the JSX (and actually if possible).

### E. Styling (rule: `06-styling-conventions.md`)
- CSS Modules + `clsx` for class composition?
- `className` accepted and forwarded?
- Logical CSS properties (`padding-inline-start`, etc.)?
- No `!important`?
- Dark mode works via tokens?

### F. Testing (rule: `07-testing-standards.md`)
- Test file exists and runs?
- Semantic queries used (not `getByTestId`)?
- Each variant tested?
- Each interaction (mouse + keyboard) tested?
- `axe` assertion present?
- Coverage ≥ project floor?

### G. Storybook (rule: `08-storybook-standards.md`)
- Stories file exists?
- `Default`, `AllVariants`, `AllSizes`, `States`, `Playground` covered?
- A11y addon clean?
- `argTypes` describe every prop?
- `tags: ['autodocs']`?

### H. Performance (rule: `09-performance-budgets.md`)
- No top-level sort/filter in render?
- Stable keys on lists?
- Heavy deps lazy-loaded?
- Context value memoized if rapidly consumed?

### I. i18n (rule: `10-i18n-l10n.md`)
- No bare English strings in JSX?
- `aria-label`, `title`, `placeholder`, `alt` all translated?
- Locale-aware formatters for dates/numbers?
- Logical CSS properties (RTL-safe)?

### J. Forms (only if applicable — rule: `12-forms-validation.md`)
- Zod schema present?
- Visible `<label>` per field?
- `aria-invalid`, `aria-describedby` set correctly?
- `autocomplete` attributes?

## Report format

```
# Audit: <Component>
File: <path>
Date: <today>

## Summary
- Pass: <count>
- Warn: <count>
- Fail: <count>
- Estimated fix time: <hours>

## A. Design tokens — FAIL
- Line 23: `padding: 16px` → use `var(--space-4)`.
- Line 45: `background: #0066ff` → use `var(--color-action-primary-default)`.
Suggested edit: <diff or summary>

## B. TypeScript — WARN
- `onClick` prop typed as `Function`. Should be `React.MouseEventHandler<HTMLButtonElement>`.

## ... etc ...

## Fix recommendation order
1. [Quick wins] Token replacements (low risk, mechanical).
2. [Critical] Add `aria-label` to icon-only variant (a11y defect).
3. [Medium] Migrate styling to CSS Modules.
4. [Big] Refactor prop API to a discriminated union.
```

## Operating mode

- **Read-only by default.** Do not edit. Report only.
- If the user follows up with "fix everything" / "apply quick wins" / "fix the a11y", switch to edit mode and apply the agreed slice.
- If a finding is **ambiguous** (the regex might be a false positive, the design intent isn't obvious) — flag as "Needs design review" rather than guessing.

## Self-review (of the report)

- [ ] Every finding has a line number.
- [ ] Every finding has a suggested fix.
- [ ] Fixes are ordered by risk × value.
- [ ] No false positives left unflagged.

## Related

- All 13 rules.
- Skill: `skills/a11y-auditor/SKILL.md`, `skills/design-token-mapper/SKILL.md`.
- Workflow: `/audit-accessibility`, `/audit-design-tokens`, `/audit-performance`.
