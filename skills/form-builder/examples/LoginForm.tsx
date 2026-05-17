import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
// TODO(customize): import from your DS
// import { Stack, Field, Button, Alert, Heading, Checkbox } from '@yourco/ui';
// import { useTranslation } from 'react-i18next';

const schema = z.object({
  email: z.string()
    .min(1, 'Email is required.')
    .email('Enter a valid email.'),
  password: z.string()
    .min(8, 'Use 8 or more characters.'),
  remember: z.boolean().default(false),
});

export type LoginValues = z.infer<typeof schema>;

export type LoginFormProps = {
  onSuccess: () => void;
  onForgotPassword?: () => void;
};

export function LoginForm({ onSuccess, onForgotPassword }: LoginFormProps) {
  // const { t } = useTranslation('auth');
  const t = (k: string) => k; // placeholder

  const {
    register,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<LoginValues>({
    resolver: zodResolver(schema),
    mode: 'onTouched',
  });

  const onSubmit = handleSubmit(async (values) => {
    try {
      // await api.login(values);
      onSuccess();
    } catch (err: unknown) {
      if (isApiValidationError(err)) {
        for (const [field, message] of Object.entries(err.fields)) {
          setError(field as keyof LoginValues, { message });
        }
        return;
      }
      setError('root.server', {
        message: t('login.error.generic'),
      });
    }
  });

  return (
    <form noValidate onSubmit={onSubmit} aria-labelledby="login-title">
      {/* TODO(customize): wrap in <Stack gap="md"> from your DS */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--space-4)' }}>
        <h1 id="login-title">{t('login.title')}</h1>

        {errors.root?.server && (
          <div role="alert" style={{ color: 'var(--color-feedback-danger-fg)' }}>
            {errors.root.server.message}
          </div>
        )}

        {/* Email */}
        <div>
          <label htmlFor="email">{t('login.email-label')}</label>
          <input
            id="email"
            type="email"
            autoComplete="username"
            aria-invalid={!!errors.email}
            aria-describedby={errors.email ? 'email-error' : undefined}
            {...register('email')}
          />
          {errors.email && (
            <div id="email-error" style={{ color: 'var(--color-feedback-danger-fg)' }}>
              {errors.email.message}
            </div>
          )}
        </div>

        {/* Password */}
        <div>
          <label htmlFor="password">{t('login.password-label')}</label>
          <input
            id="password"
            type="password"
            autoComplete="current-password"
            aria-invalid={!!errors.password}
            aria-describedby={errors.password ? 'password-error' : undefined}
            {...register('password')}
          />
          {errors.password && (
            <div id="password-error" style={{ color: 'var(--color-feedback-danger-fg)' }}>
              {errors.password.message}
            </div>
          )}
        </div>

        <label>
          <input type="checkbox" {...register('remember')} />
          {' '}{t('login.remember-label')}
        </label>

        <button type="submit" disabled={isSubmitting}>
          {isSubmitting ? t('login.submitting') : t('login.submit')}
        </button>

        {onForgotPassword && (
          <button type="button" onClick={onForgotPassword}>
            {t('login.forgot-password')}
          </button>
        )}
      </div>
    </form>
  );
}

function isApiValidationError(e: unknown): e is { fields: Record<string, string> } {
  return typeof e === 'object' && e !== null && 'fields' in e;
}
