---
name: i18n-setup
description: Wire i18next or react-intl, ICU plurals, locale-aware formatting, and RTL support into a React app.
when-to-use:
  - The app doesn't have i18n yet.
  - The user wants to add a new locale.
  - Translatable strings are leaking back into JSX bare.
when-not-to-use:
  - The app already has full i18n coverage — use the existing pipeline.
related:
  rules: [10-i18n-l10n]
  workflows: []
  skills: [form-builder]
---

# i18n Setup

## Overview

Adds end-to-end internationalization: runtime library, translation files, key extraction, ICU plurals, `Intl.*` formatters, RTL support, and Storybook integration.

The skill is opinionated: pick **i18next** for product apps with frequent string changes; pick **react-intl** (FormatJS) for apps that need richer ICU features and have stable strings.

## Inputs

- **Library** — `i18next` (default) or `react-intl`.
- **Default locale** — `en-US`.
- **Supported locales** — list.
- **TMS** — Phrase / Lokalise / Crowdin (optional).

## Outputs

- Configured i18n runtime.
- `locales/<locale>/<namespace>.json` files.
- `<App>` wrapped in the i18n provider.
- Storybook locale toolbar.

## Runbook

### Step 1. Choose and install

#### i18next

```bash
pnpm add i18next react-i18next i18next-browser-languagedetector i18next-http-backend
pnpm add -D i18next-parser
```

#### react-intl (FormatJS)

```bash
pnpm add react-intl @formatjs/intl-localematcher
pnpm add -D @formatjs/cli @formatjs/ts-transformer
```

### Step 2. Runtime setup (i18next)

```ts
// src/i18n/index.ts
import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';
import LanguageDetector from 'i18next-browser-languagedetector';
import HttpBackend from 'i18next-http-backend';

await i18n
  .use(HttpBackend)
  .use(LanguageDetector)
  .use(initReactI18next)
  .init({
    fallbackLng: 'en-US',
    supportedLngs: ['en-US', 'ja-JP', 'fr-FR', 'de-DE', 'ar-SA'],
    ns: ['common', 'account', 'orders', 'checkout'],
    defaultNS: 'common',
    interpolation: { escapeValue: false }, // React escapes
    backend: { loadPath: '/locales/{{lng}}/{{ns}}.json' },
    react: { useSuspense: true },
  });

export default i18n;
```

### Step 3. Provider

```tsx
// App.tsx
import { Suspense } from 'react';
import { I18nextProvider } from 'react-i18next';
import i18n from './i18n';

export function App() {
  return (
    <Suspense fallback={<AppSkeleton />}>
      <I18nextProvider i18n={i18n}>
        <Router />
      </I18nextProvider>
    </Suspense>
  );
}
```

### Step 4. Translation files structure

```
public/
└── locales/
    ├── en-US/
    │   ├── common.json
    │   ├── account.json
    │   ├── orders.json
    │   └── checkout.json
    ├── ja-JP/
    │   └── ...
    └── ar-SA/
        └── ...
```

Source of truth is `en-US`. Other locales translated via the TMS.

### Step 5. Key naming

```jsonc
// common.json
{
  "actions": {
    "save": "Save changes",
    "cancel": "Cancel",
    "delete": "Delete",
    "confirm": "Confirm"
  },
  "feedback": {
    "saved": "Changes saved",
    "error-generic": "Something went wrong. Try again."
  }
}
```

Pattern: `namespace.category.intent` (`common.actions.save`).

### Step 6. Plurals and gender (ICU MessageFormat)

```jsonc
// orders.json
{
  "summary": "You have {count, plural, =0 {no orders} one {# order} other {# orders}}",
  "greeting": "{gender, select, female {Welcome back, Ms. {name}} male {Welcome back, Mr. {name}} other {Welcome back, {name}}}"
}
```

Use:

```tsx
const { t } = useTranslation('orders');
t('summary', { count });
t('greeting', { gender, name });
```

### Step 7. Locale-aware formatting

Use `Intl` directly (or thin wrappers):

```ts
export function useFormatters() {
  const { i18n } = useTranslation();
  return useMemo(() => ({
    currency: (amount: number, currency: string) =>
      new Intl.NumberFormat(i18n.language, { style: 'currency', currency }).format(amount),
    date: (date: Date) =>
      new Intl.DateTimeFormat(i18n.language, { dateStyle: 'medium' }).format(date),
    relative: (date: Date) =>
      new Intl.RelativeTimeFormat(i18n.language, { numeric: 'auto' }).format(
        Math.round((date.getTime() - Date.now()) / 86_400_000), 'day',
      ),
    list: (items: string[]) =>
      new Intl.ListFormat(i18n.language, { style: 'long', type: 'conjunction' }).format(items),
  }), [i18n.language]);
}
```

Memoize per locale; constructing `Intl` instances is non-trivial.

### Step 8. RTL

In the app root, set `dir`:

```tsx
const dir = ['ar', 'he', 'fa', 'ur'].includes(i18n.language.split('-')[0]) ? 'rtl' : 'ltr';
useLayoutEffect(() => {
  document.documentElement.dir = dir;
  document.documentElement.lang = i18n.language;
}, [dir, i18n.language]);
```

Audit CSS:

```bash
grep -rn "padding-left\|padding-right\|margin-left\|margin-right\|text-align: left\|text-align: right" src/
```

Replace with logical properties.

### Step 9. Storybook integration

In `.storybook/preview.ts`:

```tsx
export const globalTypes = {
  locale: {
    description: 'Locale',
    defaultValue: 'en-US',
    toolbar: {
      icon: 'globe',
      items: [
        { value: 'en-US', title: 'English' },
        { value: 'ja-JP', title: '日本語' },
        { value: 'fr-FR', title: 'Français' },
        { value: 'ar-SA', title: 'العربية', right: '🔁 RTL' },
      ],
    },
  },
};

export const decorators = [
  (Story, { globals }) => {
    i18n.changeLanguage(globals.locale);
    document.documentElement.dir = ['ar', 'he'].includes(globals.locale.split('-')[0]) ? 'rtl' : 'ltr';
    return <Story />;
  },
];
```

### Step 10. Extraction

Configure `i18next-parser` to scan source and produce keys:

```js
// i18next-parser.config.js
export default {
  locales: ['en-US'],
  output: 'public/locales/$LOCALE/$NAMESPACE.json',
  input: ['src/**/*.{ts,tsx}'],
  keySeparator: '.',
  namespaceSeparator: ':',
};
```

Run on CI to detect new strings.

### Step 11. Pseudo-localization

For dev/QA, add a pseudo locale:

```ts
// e.g., en-XB: accents + double length
```

Pseudo-localized text exposes hardcoded strings and overflow bugs without translators.

### Step 12. Tests

- Render the app with a non-English locale and assert text appears.
- Render with `dir="rtl"` and verify layout.
- Pseudo-localize and verify nothing overflows.

## Patterns

### Pattern: HTML in translation values

```tsx
<Trans
  i18nKey="auth.terms"
  components={{
    link: <a href="/terms" />,
    strong: <strong />,
  }}
/>
```

JSON:

```json
{ "terms": "By signing up, you agree to our <link>Terms</link> and accept the <strong>privacy policy</strong>." }
```

### Pattern: Bidi mixing (LTR usernames in RTL UI)

```tsx
<Text>{t('welcome')} <bdi>{user.name}</bdi></Text>
```

## Anti-patterns

- **Concatenating fragments**: `t('hello') + ' ' + name`. Use interpolation: `t('hello', { name })`.
- **String comparison for plural**: `count === 1 ? '1 item' : N + ' items'`. Use ICU plural.
- **Hardcoded date strings**: `'1/1/2024'`. Use `Intl.DateTimeFormat`.
- **Hard-coded direction in CSS**: use logical properties.
- **Encoding HTML in JSON**: use `<Trans>` with components.

## Templates

- `templates/i18n-config.ts.template`
- `templates/translation.json.template`

## Examples

- `examples/i18n.ts` — full i18next setup.
- `examples/useFormatters.ts`
- `examples/storybook-preview.ts`

## Verification

- [ ] No bare English strings in JSX, `aria-label`, `title`, `placeholder`, `alt`.
- [ ] Pseudo-localization renders without overflow.
- [ ] RTL locale renders without flipped icons that shouldn't flip.
- [ ] Number / date / currency / list formatting locale-aware.
- [ ] Storybook locale toolbar works.

## Extending

> **TODO(customize):** Wire your TMS. Add a CI step that fails if extraction finds new English-only strings.
