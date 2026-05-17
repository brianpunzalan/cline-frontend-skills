---
name: visual-regression-tester
description: Set up and maintain visual snapshot testing via Chromatic, Playwright, or Loki — anchored on Storybook stories.
when-to-use:
  - The repo has Storybook but no visual regression.
  - A flaky visual test needs investigation.
  - A theme or token change rolls out widely.
when-not-to-use:
  - There are no stories yet — visual regression needs a story baseline.
related:
  rules: [08-storybook-standards]
  workflows: [add-story, design-review]
  skills: [storybook-writer]
---

# Visual Regression Tester

## Overview

Sets up visual regression so design changes don't sneak in. Tools, in order of recommended preference:

1. **Chromatic** — built on Storybook; lowest friction.
2. **Playwright** — own infra; works for both Storybook and full pages.
3. **Loki** — open-source Storybook visual tester.

The skill assumes the project has Storybook stories; if not, that's the prerequisite — invoke `storybook-writer` first.

## Inputs

- **Tool** — `chromatic` (default) | `playwright` | `loki`.
- **Scope** — Storybook stories (most cases) or also full pages.
- **Modes** — light/dark, locales, viewports.

## Outputs

- CI workflow file.
- Project token / config.
- Story-level parameters where needed.

## Runbook

### Step 1. Chromatic setup

```bash
pnpm add -D chromatic
```

Get a project token from chromatic.com → project settings.

```bash
# CI step:
pnpm chromatic --project-token=$CHROMATIC_PROJECT_TOKEN --exit-zero-on-changes
```

`--exit-zero-on-changes` lets the build pass while a human reviews. Make the review a required check separately.

### Step 2. Configure modes (Chromatic 7+)

In `.storybook/preview.ts`:

```tsx
export const parameters = {
  chromatic: {
    modes: {
      'light-desktop': { theme: 'light', viewport: { width: 1280, height: 800 } },
      'dark-desktop':  { theme: 'dark',  viewport: { width: 1280, height: 800 } },
      'light-mobile':  { theme: 'light', viewport: { width: 375, height: 800 } },
      'rtl':           { theme: 'light', viewport: { width: 1280, height: 800 }, dir: 'rtl', lang: 'ar' },
    },
  },
};
```

Override per story for narrow needs:

```tsx
export const ResponsiveCard: Story = {
  parameters: {
    chromatic: { modes: { 'mobile': { viewport: { width: 375 } }, 'desktop': { viewport: { width: 1280 } } } },
  },
};
```

### Step 3. Stabilize stories

Visual tests are deterministic only if inputs are deterministic.

Per `.storybook/preview.ts`:

```tsx
// Freeze the clock
parameters: {
  chromatic: {
    delay: 500,           // wait for animations
    pauseAnimationAtEnd: true,
  },
}
```

For stories with randomness:

```tsx
export const RandomList: Story = {
  parameters: {
    chromatic: { disable: false, modes: { default: {} } },
  },
  loaders: [() => { faker.seed(42); return {}; }],
};
```

For stories with network calls:

```tsx
parameters: {
  msw: { handlers: [...] },
}
```

### Step 4. CI integration

`.github/workflows/visual.yml`:

```yaml
name: Visual regression
on: pull_request
jobs:
  chromatic:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      - uses: pnpm/action-setup@v3
      - uses: actions/setup-node@v4
        with: { node-version: 20, cache: pnpm }
      - run: pnpm install --frozen-lockfile
      - run: pnpm build:storybook
      - uses: chromaui/action@v11
        with:
          projectToken: ${{ secrets.CHROMATIC_PROJECT_TOKEN }}
          exitZeroOnChanges: true
          storybookBuildDir: storybook-static
```

### Step 5. Acceptance flow

1. Engineer pushes a PR.
2. Chromatic detects visual diffs and posts a comment with a link.
3. Engineer reviews diffs:
   - "Intentional" → accept.
   - "Bug" → fix in the same PR.
4. Required check: "Visual review complete" — must pass before merge.

### Step 6. Playwright fallback

If Chromatic isn't approved, use Playwright:

```ts
// e2e/visual.spec.ts
import { test, expect } from '@playwright/test';

const stories = [
  { id: 'components-button--default', name: 'button-default' },
  { id: 'components-button--all-variants', name: 'button-all-variants' },
  // ...
];

for (const story of stories) {
  test(`visual: ${story.name}`, async ({ page }) => {
    await page.goto(`http://localhost:6006/iframe.html?id=${story.id}&viewMode=story`);
    await page.waitForLoadState('networkidle');
    await expect(page).toHaveScreenshot(`${story.name}.png`, { animations: 'disabled' });
  });
}
```

Stores baselines in `e2e/__screenshots__/`. Update with `--update-snapshots` only after design review.

### Step 7. Loki fallback (open-source)

```bash
pnpm add -D loki
```

```js
// .lokirc.json
{
  "configurations": {
    "chrome.laptop": { "target": "chrome.docker", "width": 1366, "height": 768 },
    "chrome.iphone7": { "target": "chrome.docker", "preset": "iPhone 7" }
  }
}
```

```bash
pnpm loki test
```

### Step 8. Drift management

When a token changes globally (e.g., a new brand color):

- Expect many diffs across many stories.
- Accept in a single PR.
- Tag the PR `design-system-update` so reviewers know what to expect.

When a single component changes:

- Diffs only on stories of that component (and pages that use it).
- If unrelated diffs appear → investigate (possibly a regression).

### Step 9. False positives

Common sources:

- Font loading race → use `chromatic.delay` or `await fonts.ready`.
- Animation in progress → `pauseAnimationAtEnd: true` or `prefers-reduced-motion` decorator.
- Time-of-day in UI → freeze the clock.
- Random IDs in DOM (ARIA) → don't show them in snapshots (Chromatic ignores DOM, only visual).

### Step 10. Performance

- Story count × modes drives Chromatic snapshot count.
- Disable visual testing for stories that are pure data variants:
  ```tsx
  parameters: { chromatic: { disableSnapshot: true } }
  ```
- Or, for entire docs-only stories:
  ```tsx
  tags: ['!chromatic']
  ```

## Anti-patterns

- **Snapshotting integration tests in Vitest.** Use story-anchored visual regression instead.
- **Snapshotting big DOM trees in unit tests.** Reviewers rubber-stamp; regressions slip.
- **Updating baselines without design review.** Defeats the purpose.

## Templates

- `templates/chromatic.yml.template`
- `templates/playwright-visual.spec.ts.template`

## Examples

- `examples/chromatic.config.ts`
- `examples/preview-modes.ts`

## Verification

- [ ] CI runs visual regression on every PR.
- [ ] Diff review is a required check.
- [ ] Modes cover light, dark, and at least one RTL locale (if i18n applies).
- [ ] Stories are deterministic (no clock drift, animation race, network nondeterminism).

## Extending

> **TODO(customize):** Choose your tool; delete the unused sections. Wire to your team's Slack for diff notifications.
