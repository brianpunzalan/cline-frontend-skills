---
name: a11y-auditor
description: Audit components, forms, and pages for WCAG 2.1 AA compliance and produce concrete, fix-ready findings.
when-to-use:
  - The user asks "is this accessible?" / "check the a11y" / "audit accessibility".
  - The /audit-accessibility or /audit-component workflows are running.
  - Before merging UI changes (as part of /design-review).
when-not-to-use:
  - The user wants to learn WCAG generally — point them at the WCAG quick reference.
related:
  rules: [03-accessibility-wcag, 06-styling-conventions, 12-forms-validation]
  workflows: [audit-accessibility, audit-component, design-review]
  skills: [component-creator, form-builder]
---

# Accessibility Auditor

## Overview

Detects accessibility defects with **WCAG SC citations** and **line-number-precise fixes**. Each finding includes:

1. WCAG SC reference.
2. Severity (Critical / High / Medium / Low).
3. Evidence (file + line).
4. Fix (code, not prose).

The skill prefers static analysis over runtime when both are possible, because static feedback is faster and more reproducible.

## Inputs

- **Target** — file, directory, glob, or URL.
- **Floor** — optional minimum severity (default: report everything).
- **Mode** — `report` (default) or `fix` (auto-apply where unambiguous).

## Outputs

A markdown report with:

- Summary counts by severity.
- Findings list ordered by severity.
- Aggregate insights (e.g., "12 instances of icon-only buttons missing aria-label").
- Suggested fix order with effort estimates.

## Runbook

### Step 1. Triage

| Target | Approach |
| --- | --- |
| One file | Read the file; static analysis. |
| Directory or glob | Iterate; aggregate findings. |
| URL | Run axe-core via Playwright headless. |

### Step 2. Static checks (per file)

Run all the checks below; collect findings, don't bail on the first one.

#### Semantic markup

```regex
# Suspicious patterns
<div\s+onClick=                  → likely should be <button>
<span\s+onClick=                 → likely should be <button>
<a\s+(?![^>]*href=)              → <a> without href is not focusable; should be <button>
<button(?![^>]*type=)            → button without type defaults to submit inside <form>
```

For each match:
- Check if there's a nearby `role="..."` mitigating the issue.
- Compose a finding with the suggested fix.

#### Accessible name

For every interactive element (`button`, `a`, `input`, custom widgets):

- Has visible text content (`>...</button>`)?
- Has `aria-label`?
- Has `aria-labelledby`?
- Has `<label htmlFor>` (form inputs)?

If none → CRITICAL. WCAG 4.1.2.

#### Focus handling

```regex
outline:\s*0
outline:\s*none
:focus\s*{[^}]*outline:\s*(0|none)
```

Each match without a `:focus-visible` replacement → HIGH. WCAG 2.4.7.

#### Color and contrast (token-level)

For each CSS pair `color: X` + `background: Y` (or background-color), look up the tokens and compute contrast. Flag if:

- Body text < 4.5:1 → HIGH. WCAG 1.4.3.
- Large text (≥ 18.66px or 14pt + bold) < 3:1 → HIGH.
- Interactive control boundary < 3:1 → MEDIUM. WCAG 1.4.11.

If the values are tokens (`var(--color-*)`), look up resolved values from the token surface declared in `.clinerules/04-design-tokens.md`.

#### Forms

For each `<input>` / `<textarea>` / `<select>`:

- Linked `<label>` (via `htmlFor`)?
- `aria-describedby` for hint and error?
- `aria-invalid` when an error is showing?
- Required indicator both visual and `aria-required`?
- `autocomplete` attribute appropriate for the field type?

#### Headings

For each file with multiple headings:

- `<h1>` present (page-level)?
- Heading sequence monotonic (no `h1 → h3` skip)?

#### Images

```regex
<img(?![^>]*alt=)
<img\s+alt=""\s+(?!aria-hidden)
```

- `<img>` without `alt` → HIGH. WCAG 1.1.1.
- `<img alt="">` for non-decorative content → review.

#### Motion

```regex
transition:[^;]+
animation:[^;]+
```

Check the file for `@media (prefers-reduced-motion: reduce)`. If absent and motion present → MEDIUM. WCAG 2.3.3.

#### ARIA misuse

```regex
role="button"                    → if on a non-button, prefer <button>
aria-hidden="true"               → must not contain focusable elements
aria-label="\s*"                 → empty aria-label is a defect
role="presentation"\s+role="..." → conflict
```

### Step 3. Runtime checks (if URL available)

```bash
npx playwright launch <url>
# Run axe-core, pa11y, Lighthouse a11y
```

Aggregate results with static findings; deduplicate.

### Step 4. Compose the report

Use the format in `templates/audit-report.md.template`. Order findings by severity, then by file.

### Step 5. Fix mode (only if user opts in)

For each unambiguous finding:

- Apply the fix from the report.
- Run typecheck and tests on the changed file.
- Re-run the audit on the file. Confirm the finding is gone.

For ambiguous findings (e.g., "this image's alt is unclear"), keep in the report — don't guess.

## Patterns

### Pattern: Icon-only button fix

```tsx
// Before
<button onClick={onClose}><IconX /></button>

// After
<IconButton aria-label="Close" icon={<IconX />} onClick={onClose} />
```

### Pattern: Form error wiring

```tsx
<Field>
  <Field.Label htmlFor="email">Email</Field.Label>
  <Field.Input
    id="email"
    type="email"
    aria-invalid={!!errors.email}
    aria-describedby={errors.email ? 'email-error' : undefined}
    {...register('email')}
  />
  {errors.email && (
    <Field.Error id="email-error">{errors.email.message}</Field.Error>
  )}
</Field>
```

### Pattern: Focus visible

```css
.root:focus {
  outline: none;
}
.root:focus-visible {
  outline: 2px solid var(--color-border-focus);
  outline-offset: 2px;
}
```

### Pattern: Reduced motion

```css
.root { transition: transform var(--duration-base) var(--easing-standard); }

@media (prefers-reduced-motion: reduce) {
  .root { transition: none; }
}
```

## Anti-patterns

- **Adding `role="button"` to a `<div>` "to make it accessible".** Use a `<button>`.
- **`aria-label` that duplicates the visible text.** Redundant; remove the label.
- **`tabindex="-1"` on focusable controls "to fix focus order".** Reorder DOM instead.
- **`alt="image"` or `alt="icon"`.** Either describe the content or use `alt=""` if decorative.
- **`aria-hidden="true"` on a focusable element.** Screen readers will read it via focus.

## Examples

- `examples/findings-report.md` — a fully-formed example report.
- `examples/before-after-icon-button.tsx` — fix for icon-only buttons.
- `examples/before-after-form.tsx` — fix for form error wiring.

## Verification

Before reporting done:

- [ ] Every finding cites a WCAG SC.
- [ ] Every finding has a file + line number.
- [ ] Every finding has a concrete code fix.
- [ ] Severity is honest (not all critical, not all low).
- [ ] False positives flagged with "Suspected false positive — confirm" rather than reported.

## Extending

> **TODO(customize):** Add house-specific rules:
> - Require `data-analytics` on every interactive element (not a WCAG rule, but house policy).
> - Forbid colored backgrounds on text without the DS `<TextOnColor>` primitive.
> - Require `lang` attribute on root for SPA roots.
> Add these as additional static checks in this skill's runbook.
