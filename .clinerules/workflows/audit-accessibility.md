# /audit-accessibility

Audit a component, page, or feature for WCAG 2.1 AA compliance. Report findings with line numbers, severity, and fixes.

## Inputs

- **Target** — file path, directory, or URL (deployed preview).
- (Optional) **Severity floor** — only report Critical, High, and above. Default: report everything.

## Steps

### 1. Triage the target

- Single component → static analysis + JSX inspection.
- Page or feature → trace the component tree from the entry.
- URL → run `axe-core` via Playwright headless.

### 2. Static checks (per file)

For each interactive element, verify:

- **Role** is semantic (`button`, `a`, `input`, etc., or a known DS primitive).
- **Accessible name** exists (text, `aria-label`, `aria-labelledby`).
- **Keyboard activation** is supported (no `<div onClick>`).
- **Focus visible** — no `outline: none` without a replacement focus ring.
- **`aria-*` attributes** match the role (e.g., `aria-expanded` on disclosure triggers).
- **Disabled state** uses `disabled` attribute, not just `aria-disabled`, unless the element must remain focusable.

For images:

- `alt` present and meaningful (or empty for decorative).
- No `alt` describing the file name.

For forms (see rule `12-forms-validation.md`):

- Every input has a visible `<label>`.
- Errors associated via `aria-describedby`.
- `aria-invalid` set correctly.
- `autocomplete` attributes present.

For headings:

- Single `<h1>` per page.
- No heading skips (`h1` → `h3`).

For color and contrast:

- Flag any non-token color usage (defer to design-token audit).
- Pull tokens and verify pairs meet 4.5:1 (text) / 3:1 (UI).

### 3. Runtime checks

If a URL is available:

- Run `axe-core` (via Playwright) headlessly.
- Run Lighthouse a11y audit.
- Optionally, run pa11y for additional checks.

### 4. Manual verification checklist

Walk through:

- [ ] Tab through the entire interface. Focus order matches visual order.
- [ ] All interactive elements reachable. Nothing trapped (except intentional modal traps).
- [ ] `Esc` closes dismissable surfaces.
- [ ] `Enter` / `Space` activate buttons and toggles.
- [ ] Arrows navigate composite widgets.
- [ ] Screen reader announces each interactive element with a meaningful name and role.

### 5. Report format

```
# A11y Audit: <target>
Standard: WCAG 2.1 AA
Date: <today>

## Summary
- Critical: 2     (blockers — break the experience for AT users)
- High: 5         (significant friction)
- Medium: 3       (small friction or polish)
- Low: 1          (best practice)

## Findings

### #1 [CRITICAL] Icon-only buttons missing accessible name
File: src/components/Toolbar/Toolbar.tsx:42
WCAG: 4.1.2 (Name, Role, Value)

```tsx
<button onClick={onSave}><IconSave /></button>
```

Screen readers announce this as "button" with no name.

**Fix:**
```tsx
<IconButton aria-label="Save" icon={<IconSave />} onClick={onSave} />
```

### #2 [HIGH] Form errors not announced
File: src/features/Account/AccountForm.tsx:88
WCAG: 3.3.1 (Error Identification), 4.1.3 (Status Messages)

The error message renders below the input but isn't linked via aria-describedby and isn't in a live region.

**Fix:**
```tsx
<Field.Input id="email" aria-describedby="email-error" aria-invalid={!!errors.email} {...register('email')} />
{errors.email && <Field.Error id="email-error">{errors.email.message}</Field.Error>}
```

The `<Field.Error>` is already in an `aria-live="polite"` region, so updates announce automatically.

...
```

### 6. Fix recommendations

Order by impact:

1. **Critical** — block the experience. Fix immediately.
2. **High** — significant friction. Fix this sprint.
3. **Medium** — polish. Fix in the next iteration.
4. **Low** — best practice / future-proofing.

### 7. Operating mode

- Read-only by default. Report findings; do not auto-fix.
- If the user says "fix the criticals" → switch to edit mode, fix just those.
- If a finding is ambiguous → flag rather than guess.

### 8. Self-review

- [ ] Every finding cites a WCAG SC.
- [ ] Every finding has a line number.
- [ ] Every finding has a concrete fix (code, not prose).
- [ ] Severity is honest.

## Related

- Rule: `.clinerules/03-accessibility-wcag.md`
- Skill: `skills/a11y-auditor/SKILL.md`
- Workflow: `/audit-component`
- Tooling: `axe-core`, `@axe-core/react`, `pa11y`, Lighthouse.
