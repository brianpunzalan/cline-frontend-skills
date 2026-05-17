---
name: form-builder
description: Build accessible forms with React Hook Form + Zod, complete error UX, and DS Field primitives.
when-to-use:
  - The user asks for a form, sign-in/up flow, settings panel, or any data-entry UI.
  - The /new-form workflow is running.
when-not-to-use:
  - A single-input search box — use a search-friendly input + debounce, no full RHF.
related:
  rules: [12-forms-validation, 03-accessibility-wcag, 10-i18n-l10n]
  workflows: [new-form]
  skills: [component-creator, a11y-auditor, component-tester]
---

# Form Builder

## Overview

Generates a complete, accessible form: Zod schema, RHF setup, DS-primitive field rendering, server-error mapping, optimistic states, and tests.

The form's surface area is wide — labels, errors, autocomplete, focus, submission, async validation. This skill encodes the defaults so the developer can focus on business logic.

## Inputs

- **Form name** and **purpose**.
- **Fields** — list with type and constraints (or a Zod schema).
- **Submit behavior** — endpoint, success action.
- **Validation mode** — `onSubmit` (default), `onTouched`, `onChange`.

## Outputs

```
<Feature>/
├── <Form>.tsx          # Component
├── <Form>.test.tsx
├── <Form>.stories.tsx
└── schema.ts           # Zod schema + inferred types
```

## Runbook

### Step 1. Zod schema first

The schema is the source of truth. Types flow from `z.infer<typeof schema>`.

```ts
export const schema = z.object({
  email: z.string().min(1, 'Email is required.').email('Enter a valid email.'),
  password: z.string().min(8, 'Use 8 or more characters.'),
  remember: z.boolean().default(false),
});
export type FormValues = z.infer<typeof schema>;
```

Rules:
- One message per validation rule, in user voice.
- Localized via i18n if the project supports it.
- Avoid encoding business logic in the schema (e.g., "username is unique" — that's async).

### Step 2. Decide validation mode

| Form | Mode | Why |
| --- | --- | --- |
| Login / signup quick | `onSubmit` | Don't pester before they finish typing |
| Multi-section account / settings | `onTouched` | Validate after blur |
| Live wizard / preview | `onChange` (debounced) | User sees state update with input |

### Step 3. Component skeleton

```tsx
export function LoginForm({ onSuccess }: { onSuccess: () => void }) {
  const { t } = useTranslation();
  const { register, handleSubmit, formState: { errors, isSubmitting }, setError } = useForm<FormValues>({
    resolver: zodResolver(schema),
    mode: 'onTouched',
  });

  const onSubmit = handleSubmit(async (values) => {
    try {
      await api.login(values);
      onSuccess();
    } catch (err) {
      mapServerError(err, setError);
    }
  });

  return (
    <form noValidate onSubmit={onSubmit} aria-labelledby="login-title">
      {/* ... */}
    </form>
  );
}
```

### Step 4. Field rendering

Use DS Field primitives consistently:

```tsx
<Field>
  <Field.Label htmlFor="email">{t('login.email-label')}</Field.Label>
  <Field.Hint id="email-hint">{t('login.email-hint')}</Field.Hint>
  <Field.Input
    id="email"
    type="email"
    autoComplete="username"
    aria-describedby={clsx('email-hint', errors.email && 'email-error')}
    aria-invalid={!!errors.email}
    {...register('email')}
  />
  {errors.email && (
    <Field.Error id="email-error">{errors.email.message}</Field.Error>
  )}
</Field>
```

Invariants (per field):

- Visible `<label>` with `htmlFor` matching the input `id`.
- `aria-describedby` accumulates hint + error IDs.
- `aria-invalid` only when error is showing.
- `autocomplete` set per WHATWG list.

### Step 5. Server error mapping

```ts
function mapServerError(err: unknown, setError: UseFormSetError<FormValues>) {
  if (err instanceof ApiValidationError) {
    for (const [field, message] of Object.entries(err.fields)) {
      setError(field as keyof FormValues, { message });
    }
    return;
  }
  setError('root.server', {
    message: err instanceof Error ? err.message : 'Something went wrong.',
  });
}
```

Render `root.server` errors in a top-of-form `<Alert role="alert">`.

### Step 6. Submit button

```tsx
<Button type="submit" variant="primary" isLoading={isSubmitting} disabled={isSubmitting}>
  {t('login.submit')}
</Button>
```

- Show loading state inside the button — don't replace it.
- Disabled while submitting to prevent double-submit (idempotency).

### Step 7. Multi-step forms

For multi-step:

- Single form object with nested values per step, OR
- Separate forms per step, with a Zustand store accumulating values.

Either way:
- Show progress with `aria-current="step"`.
- Validate the current step before advancing.
- Persist state to `sessionStorage` for resume-on-refresh.

### Step 8. Async validation (username, email taken)

```ts
const debouncedCheck = useMemo(() => debounce(async (value: string) => {
  const res = await api.checkUsername(value);
  return res.available;
}, 300), []);

// On blur:
const onBlurUsername = async () => {
  const value = getValues('username');
  const available = await debouncedCheck(value);
  if (!available) setError('username', { message: t('signup.username-taken') });
};
```

Don't async-validate on every keystroke unless the UX requires it; debounce.

### Step 9. Tests

Cover at minimum:

- Renders all fields.
- Shows inline errors after invalid blur.
- Disables submit while submitting.
- Calls `onSuccess` after success.
- Maps server validation errors to fields.
- Generic server errors show in top alert.
- `axe` clean in pristine, error, and submitting states.
- Submits via Enter from any input.

### Step 10. Stories

- `Default` (empty)
- `WithErrors` (post-blur invalid state)
- `Submitting`
- `ServerError`
- `LongLabels` (RTL + i18n stress test)

## Patterns

### Pattern: Date field with DS DatePicker

```tsx
<Controller
  control={control}
  name="birthDate"
  render={({ field, fieldState }) => (
    <Field>
      <Field.Label htmlFor="birthDate">Date of birth</Field.Label>
      <DatePicker
        id="birthDate"
        value={field.value}
        onChange={field.onChange}
        onBlur={field.onBlur}
        aria-invalid={!!fieldState.error}
      />
      {fieldState.error && <Field.Error>{fieldState.error.message}</Field.Error>}
    </Field>
  )}
/>
```

Native inputs use `register`; non-native (DatePicker, Combobox) use `<Controller>`.

### Pattern: Conditional fields

```tsx
const isShipping = watch('saveAsShippingAddress');

{isShipping && (
  <Field>
    <Field.Label htmlFor="shippingAddress">Shipping address</Field.Label>
    {/* ... */}
  </Field>
)}
```

Validation of conditional fields should be conditional too:

```ts
z.object({
  saveAsShipping: z.boolean(),
  shippingAddress: z.string().optional(),
}).superRefine((data, ctx) => {
  if (data.saveAsShipping && !data.shippingAddress) {
    ctx.addIssue({ code: 'custom', path: ['shippingAddress'], message: 'Required' });
  }
});
```

### Pattern: Dependent fields

```tsx
const country = watch('country');
useEffect(() => {
  setValue('state', ''); // reset when country changes
}, [country, setValue]);
```

## Anti-patterns

- **Placeholder as label.** Always have a visible `<label>`.
- **`autoComplete="off"` on real fields.** Browsers ignore it for important fields and it hurts UX.
- **Capturing Enter to prevent submit.** Submit should work from any focused input.
- **Disabling submit when the form is invalid.** Show errors instead; let the user try.
- **Validating in `useEffect`.** Use Zod and the resolver.
- **Mirroring RHF state into `useState`.** One source of truth.

## Templates

- `templates/form.tsx.template`
- `templates/form.test.tsx.template`
- `templates/zod-schema.ts.template`

## Examples

- `examples/LoginForm.tsx`
- `examples/CheckoutAddressForm.tsx`
- `examples/MultiStepSignupForm.tsx`

## Verification

- [ ] Every field has a visible `<label>`.
- [ ] `aria-invalid` and `aria-describedby` wired.
- [ ] Submit disabled while `isSubmitting`.
- [ ] Server errors map to fields.
- [ ] `autocomplete` attributes correct per field.
- [ ] Submitting via Enter from any input works.
- [ ] `axe` clean in pristine, error, submitting.

## Extending

> **TODO(customize):** Wire your TMS keys, your default analytics events on form submit, and your house password-strength meter.
