---
name: storybook-writer
description: Author CSF3 Storybook stories with thorough controls, a11y addon coverage, and optional play-function interactions.
when-to-use:
  - A new component needs documentation.
  - The /add-story or /new-component workflow is running.
  - A prop changes and the story must drift-check.
when-not-to-use:
  - The story is for a non-component utility (a hook, a helper) — those don't belong in Storybook.
related:
  rules: [08-storybook-standards]
  workflows: [add-story, new-component, design-review]
  skills: [component-creator, component-tester]
---

# Storybook Writer

## Overview

Produces idiomatic CSF3 stories: typed meta, descriptive argTypes, the full set of canonical stories per the design system standard, and play functions for behavior documentation.

A story is **documentation by demonstration**. If a reader can't understand what a component does from its stories, the stories are insufficient.

## Inputs

- Path to the component or the component's source.
- (Optional) List of variants/states the user wants stories for.

## Outputs

A `<Component>.stories.tsx` file co-located with the component.

## Runbook

### Step 1. Inventory the component

From the component source, extract:

- Props (name, type, default, JSDoc).
- Variants and sizes (typically string-union props).
- States (loading, disabled, error, empty, etc.).
- Compound parts (Header, Body, etc.).
- Required context (theme provider, router, query client).

### Step 2. Choose the story set

Required stories for every component:

1. **Default** — minimal props.
2. **AllVariants** — every value of `variant` in a single visual.
3. **AllSizes** — every value of `size`.
4. **States** — each state (Disabled, Loading, etc.) as its own story.
5. **Playground** — exposes controls for live editing.

Add when applicable:

- **WithIcon**, **LongText**, **InAForm**, **RTL**, **Dark**.
- **Compound** — full compound composition.
- **Interactive** — `play` function demonstrating behavior.

### Step 3. Write meta

```tsx
const meta = {
  title: 'Components/<Name>',
  component: <Name>,
  parameters: {
    layout: 'centered',                   // or 'padded' or 'fullscreen'
    docs: {
      description: {
        component: '<one-line summary>. <when to use sentence>.',
      },
    },
    a11y: {
      // override rules only when documented; never disable wholesale
    },
  },
  tags: ['autodocs'],
  argTypes: {
    // Group with table.category: 'Appearance' | 'Behavior' | 'Accessibility'
  },
  args: { /* sane defaults */ },
} satisfies Meta<typeof <Name>>;
```

### Step 4. argTypes — every prop

For each prop:

```tsx
{
  control: '<inline-radio | select | boolean | text | object | number | color | date | range>',
  options: [...],                         // for radio / select
  description: 'What this prop does.',
  table: {
    type: { summary: 'union | description' },
    defaultValue: { summary: 'the actual default' },
    category: 'Appearance' | 'Behavior' | 'Accessibility',
  },
}
```

For props that shouldn't be playable (refs, complex objects):

```tsx
{
  table: { disable: true },
}
```

For event props:

```tsx
{
  control: false,
  action: 'clicked',     // or use args: { onClick: fn() }
}
```

### Step 5. Stories with `render` for grids

```tsx
export const AllVariants: Story = {
  parameters: { controls: { exclude: ['variant'] } },
  render: (args) => (
    <Stack direction="row" gap="md">
      {(['primary','secondary','ghost','danger'] as const).map((v) => (
        <Button {...args} key={v} variant={v}>{v}</Button>
      ))}
    </Stack>
  ),
};
```

### Step 6. Play functions for behavior

```tsx
export const SubmitsOnEnter: Story = {
  args: { onSubmit: fn() },
  play: async ({ canvasElement, args }) => {
    const canvas = within(canvasElement);
    const input = canvas.getByRole('textbox', { name: /email/i });
    await userEvent.type(input, 'name@example.com');
    await userEvent.keyboard('{Enter}');
    await expect(args.onSubmit).toHaveBeenCalled();
  },
};
```

Play functions also run under `test-storybook` — they're integration tests for free.

### Step 7. Accessibility

- Verify the a11y addon panel is clean for each story.
- For stories that intentionally show a state with limited contrast (a "Disabled" demo), document with a story-level a11y override that excludes the rule:

```tsx
parameters: {
  a11y: {
    config: { rules: [{ id: 'color-contrast', enabled: false }] },
  },
},
```

Disabling rules requires a comment justifying it.

### Step 8. Visual coverage

For visual regression (Chromatic / Playwright):

```tsx
parameters: {
  chromatic: {
    viewports: [320, 768, 1280],          // for responsive components
    modes: {
      light: { theme: 'light' },
      dark: { theme: 'dark' },
      rtl: { dir: 'rtl' },
    },
  },
},
```

### Step 9. MDX for composite components

For composite/compound components, add a `<Name>.mdx`:

```mdx
import { Meta, Canvas, Controls, Title, Subtitle, Description, Primary } from '@storybook/blocks';
import * as Stories from './<Name>.stories';

<Meta of={Stories} />
<Title /><Subtitle /><Description />

## When to use
## When not to use
## Anatomy
<Canvas of={Stories.Anatomy} />
## Variants
<Canvas of={Stories.AllVariants} />
## Behavior
## Do / Don't
## Related components
```

### Step 10. Drift check

If the component already exists and is being changed:

1. Read the existing stories file.
2. For each new prop in the component → add an `argTypes` entry.
3. For each removed prop → remove from `argTypes`.
4. For each new variant → ensure `AllVariants` includes it.
5. For each new state → add a dedicated story.

## Patterns

### Pattern: Decorator for required providers

```tsx
const meta = {
  // ...
  decorators: [
    (Story) => (
      <ThemeProvider theme="light">
        <QueryClientProvider client={queryClient}>
          <Story />
        </QueryClientProvider>
      </ThemeProvider>
    ),
  ],
} satisfies Meta<typeof Component>;
```

### Pattern: Args with `fn()` for spies

```tsx
import { fn } from '@storybook/test';

const meta = {
  args: { onClick: fn(), onChange: fn() },
} satisfies Meta<typeof Component>;
```

`fn()` produces a spy that surfaces in the Actions panel **and** is assertable in play functions.

### Pattern: Toolbar for locale / theme

In `.storybook/preview.ts`:

```tsx
export const globalTypes = {
  locale: {
    description: 'Locale',
    defaultValue: 'en-US',
    toolbar: {
      icon: 'globe',
      items: [{ value: 'en-US', title: 'English' }, { value: 'ja-JP', title: '日本語' }, { value: 'ar-SA', title: 'العربية', right: '🔁 RTL' }],
    },
  },
};
```

## Anti-patterns

- **`Default` story that uses non-default args.** Confusing for docs.
- **Multiple stories that differ only by `args`.** Use `argTypes` and one Playground.
- **`getByTestId` in play functions.** Use semantic queries — same rules as RTL.
- **Importing test utilities outside of `play`.** Belongs in the test file.

## Templates

- `templates/component.stories.tsx.template`
- `templates/component.mdx.template`

## Examples

- `examples/Button.stories.tsx` — primitive with full variant grid.
- `examples/Tabs.stories.tsx` — compound with controlled + uncontrolled.
- `examples/LoginForm.stories.tsx` — form with play-function submit.

## Verification

- [ ] `Default`, `AllVariants`, `AllSizes`, state stories, `Playground` all present.
- [ ] `argTypes` covers every public prop.
- [ ] `tags: ['autodocs']` set.
- [ ] A11y addon clean for every story.
- [ ] Play functions use semantic queries.
- [ ] Decorators provide all required context (theme, router, query).

## Extending

> **TODO(customize):** If you use Chromatic, set `parameters.chromatic.modes` defaults globally in `.storybook/preview.ts`. If you have a house "data-mock" pattern, document the decorator usage here.
