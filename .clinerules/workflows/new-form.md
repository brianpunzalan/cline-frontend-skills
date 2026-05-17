# /new-form

Build a fully-validated, accessible form with React Hook Form + Zod, using DS field primitives.

## Inputs

- **Form name** — `LoginForm`, `OrderAddressForm`.
- **Fields** — list of field name + type + constraints (or a Zod schema if the user provides one).
- **Submit behavior** — endpoint, success action (toast + navigate), error mapping.

If fields aren't provided, ask in one batch via `AskUserQuestion`.

## Steps

### 1. Define the Zod schema first

```ts
import { z } from 'zod';

export const loginSchema = z.object({
  email: z.string().email({ message: 'Enter a valid email.' }),
  password: z.string().min(8, { message: 'Use 8 or more characters.' }),
  remember: z.boolean().default(false),
});

export type LoginValues = z.infer<typeof loginSchema>;
```

Rules:
- One message per validation rule, written in user voice.
- Treat the schema as the source of truth — TypeScript types are derived.
- Localize via `setErrorMap` if the project uses i18n.

### 2. Scaffold the form

```
src/features/<feature>/
├── <FormName>.tsx
├── <FormName>.test.tsx
├── <FormName>.stories.tsx
└── schema.ts
```

### 3. Build with RHF + DS Field primitives

```tsx
export function LoginForm({ onSuccess }: { onSuccess: () => void }) {
  const { t } = useTranslation();
  const { register, handleSubmit, formState: { errors, isSubmitting }, setError } = useForm<LoginValues>({
    resolver: zodResolver(loginSchema),
    mode: 'onTouched',
  });

  const onSubmit = handleSubmit(async (values) => {
    try {
      await api.login(values);
      onSuccess();
    } catch (err) {
      if (err instanceof ApiValidationError) {
        for (const [field, message] of Object.entries(err.fields)) {
          setError(field as keyof LoginValues, { message });
        }
        return;
      }
      setError('root.server', { message: t('login.error.generic') });
    }
  });

  return (
    <form noValidate onSubmit={onSubmit} aria-labelledby="login-title">
      <Stack gap="md">
        <Heading id="login-title" level={1}>{t('login.title')}</Heading>

        {errors.root?.server && (
          <Alert variant="danger" role="alert">{errors.root.server.message}</Alert>
        )}

        <Field>
          <Field.Label htmlFor="email">{t('login.email-label')}</Field.Label>
          <Field.Input
            id="email"
            type="email"
            autoComplete="username"
            aria-invalid={!!errors.email}
            aria-describedby={errors.email ? 'email-error' : undefined}
            {...register('email')}
          />
          {errors.email && <Field.Error id="email-error">{errors.email.message}</Field.Error>}
        </Field>

        <Field>
          <Field.Label htmlFor="password">{t('login.password-label')}</Field.Label>
          <Field.Input
            id="password"
            type="password"
            autoComplete="current-password"
            aria-invalid={!!errors.password}
            aria-describedby={errors.password ? 'password-error' : undefined}
            {...register('password')}
          />
          {errors.password && <Field.Error id="password-error">{errors.password.message}</Field.Error>}
        </Field>

        <Checkbox id="remember" label={t('login.remember-label')} {...register('remember')} />

        <Button type="submit" variant="primary" isLoading={isSubmitting}>
          {t('login.submit')}
        </Button>
      </Stack>
    </form>
  );
}
```

### 4. Form-specific guarantees

- `<form noValidate>` so browser-default validation doesn't conflict with custom messages.
- Every field has a visible `<label>` — placeholders are not labels.
- `aria-invalid`, `aria-describedby` are set conditionally on error presence.
- Required fields display a visual indicator (asterisk via DS, with `aria-hidden`) **and** are marked in Zod.
- `autocomplete` attributes set per WHATWG list (see `.clinerules/12-forms-validation.md`).
- Server errors map back to the originating field via `setError`.
- Generic server errors show in a top-of-form `<Alert role="alert">`.
- Submit button disabled while `isSubmitting`, with a loading indicator.
- Pressing Enter from any input submits.

### 5. Tests

```tsx
describe('LoginForm', () => {
  it('shows inline errors for invalid email after blur', async () => { /* ... */ });
  it('disables submit while submitting', async () => { /* ... */ });
  it('maps server validation errors to fields', async () => { /* ... */ });
  it('calls onSuccess after successful login', async () => { /* ... */ });
  it('passes axe a11y audit in both pristine and error states', async () => { /* ... */ });
});
```

### 6. Storybook

- `Default` — empty form.
- `WithValidationErrors` — fields filled with invalid values, post-blur state.
- `Submitting` — `isSubmitting=true`.
- `ServerError` — top-of-form alert.
- `LongLabels` — RTL and long-locale test.

### 7. Self-review

- [ ] Zod schema is the source of truth.
- [ ] No `aria-label` where a visible `<label>` would do.
- [ ] Submit Enter from any focused input.
- [ ] Error region linked via `aria-describedby`.
- [ ] Server errors map back to fields.
- [ ] `axe` clean in pristine and error states.

## Related

- Rule: `.clinerules/12-forms-validation.md`
- Skill: `skills/form-builder/SKILL.md`
- Template: `templates/form.tsx.template`
