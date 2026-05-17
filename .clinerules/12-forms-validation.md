# Forms & Validation

Forms are the highest-risk surface for usability and accessibility regressions. Treat every form as a contract: clear, forgiving, fast.

## Stack

| Concern | Tool |
| --- | --- |
| Form state | React Hook Form |
| Schema validation | Zod |
| Validation glue | `@hookform/resolvers/zod` |
| Async validation | Zod's `.refine()` / `.superRefine()` with TanStack Query |
| Field primitives | DS field components (`Field`, `Input`, `Select`, `Combobox`, `DatePicker`) |
| Submit handling | RHF `handleSubmit` → mutation |

## Form shape — labels, errors, help

Every field is rendered as a **Field group**, never a bare input:

```tsx
<Field>
  <Field.Label htmlFor="email">Email</Field.Label>
  <Field.Hint id="email-hint">We'll send you a verification link.</Field.Hint>
  <Field.Input
    id="email"
    type="email"
    autoComplete="email"
    aria-describedby="email-hint email-error"
    aria-invalid={!!errors.email}
    {...register('email')}
  />
  {errors.email && (
    <Field.Error id="email-error">{errors.email.message}</Field.Error>
  )}
</Field>
```

Anatomy invariants:

- `<label>` is **always** visible — placeholder is not a label.
- `aria-describedby` includes both hint and error IDs.
- `aria-invalid={true}` only when there is a visible error.
- Submit button label describes the action (`Save changes`, `Sign in`), not the verb generically.

## Validation modes

RHF supports several `mode` values. Defaults:

| Form type | Mode | Why |
| --- | --- | --- |
| Login / quick | `onSubmit` | Don't pester users mid-input |
| Account / multi-section | `onTouched` | Validate after blur |
| Live preview / wizard | `onChange` (with debounce) | Errors update with input |
| Async username / email check | `onBlur` | Avoids spamming the server |

## Error message rules

- **Specific**: "Use 8+ characters" not "Invalid".
- **Actionable**: tell the user what to do.
- **Polite**: "We couldn't find an account with that email" not "Invalid email".
- **Localized**: error messages flow through i18n.
- **Announced**: errors live in an `aria-live="polite"` region so screen readers get them.
- **Inline + summary** for long forms: each field has its message; the top of the form has a summary that links to each field.

## Autocomplete / autofill hints

Every input has the right `autocomplete` attribute:

```
autocomplete="name"
autocomplete="given-name" / "family-name"
autocomplete="email"
autocomplete="username"
autocomplete="current-password" / "new-password" / "one-time-code"
autocomplete="street-address" / "address-line1" / ...
autocomplete="postal-code" / "country-name"
autocomplete="cc-number" / "cc-exp" / "cc-csc"
autocomplete="tel" / "tel-national"
```

Full list: https://html.spec.whatwg.org/multipage/form-control-infrastructure.html#autofill

## Input types and inputmode

| Field | `type` | `inputmode` | Notes |
| --- | --- | --- | --- |
| Email | `email` | (default) | Brings up @ keyboard on mobile |
| Phone | `tel` | `tel` | |
| Numeric (not a number, e.g. PIN) | `text` | `numeric` | `pattern="[0-9]*"` |
| Number (calculations) | `number` | `decimal` | Avoid; `type="text" inputmode="decimal"` is more forgiving |
| URL | `url` | `url` | |
| Search | `search` | `search` | Adds OS-native clear button |
| Date | `date` | (default) | DS `<DatePicker>` usually preferred for UX |
| Password | `password` | (default) | Pair with show/hide toggle |

## Async validation

Async checks (username taken, coupon valid):

```ts
const schema = z.object({
  username: z.string()
    .min(3)
    .refine(
      async (val) => {
        const res = await api.checkUsername(val);
        return res.available;
      },
      { message: 'Username is taken' },
    ),
});
```

In practice, debounce + cache via TanStack Query and call manually from a `useEffect` or `onBlur` — avoid awaiting in a Zod schema that runs on every keystroke.

## Multi-step forms

- **State**: keep all step values in a single RHF form (via nested objects) or a Zustand store that persists.
- **Navigation**: validate the current step before advancing; allow free movement only after completion.
- **Progress**: visible step indicator with `aria-current="step"`.
- **Resumability**: persist to `sessionStorage` so refresh doesn't wipe.

## Submission

```tsx
const onSubmit = handleSubmit(async (values) => {
  try {
    await saveAccount.mutateAsync(values);
    toast.success(t('account.save.success'));
    navigate('/account');
  } catch (err) {
    if (err instanceof ApiValidationError) {
      // Map server errors back to fields
      for (const [field, message] of Object.entries(err.fields)) {
        setError(field as keyof FormValues, { message });
      }
      return;
    }
    toast.error(t('account.save.error'));
  }
});
```

- Disable the submit button while `isSubmitting`.
- Show a loading indicator inside the button (don't replace the button).
- Server-side validation errors map back to the field they belong to.
- After success: navigate, toast, or clear the form — never leave the user wondering.

## Dangerous submissions

- Destructive actions: confirm via the DS `<ConfirmDialog>` with the typed name of the resource.
- Money-moving forms: show a final review screen.
- Idempotency: include a client-generated `Idempotency-Key` header on retries.

## Accessibility checklist (per form)

- [ ] Every input has a visible `<label>`.
- [ ] Required fields marked visually and with `aria-required`.
- [ ] Errors associated via `aria-describedby` and announced.
- [ ] `aria-invalid` set when an error is showing.
- [ ] Submit button reflects loading state and remains focusable.
- [ ] Tab order matches visual order.
- [ ] Submitting via Enter from any focused input works (don't capture).
- [ ] No keyboard traps in compound inputs (DatePicker, Combobox).
- [ ] Form survives a missing-JS test where possible (progressive enhancement).

## Forbidden

- `<form>` without `onSubmit` (use `e.preventDefault()` or rely on RHF).
- Submitting on input change of a single field (search forms can debounce instead).
- Validating with regex when Zod has a primitive (`z.string().email()` beats hand-rolled).
- Stripping characters silently (auto-uppercasing, stripping spaces) — preserve user input, normalize on submit.
- Custom focus rings that fail contrast.
