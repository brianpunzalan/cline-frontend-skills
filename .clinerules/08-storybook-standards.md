# Storybook Standards

Storybook is the **canonical documentation** for every component. If it isn't in Storybook, it doesn't exist.

## Versioning

- Storybook 7+ with **CSF3** (Component Story Format 3).
- Required addons:
  - `@storybook/addon-essentials`
  - `@storybook/addon-a11y`
  - `@storybook/addon-interactions`
  - `@storybook/addon-themes`
  - `@chromatic-com/storybook` *(if Chromatic is used)*

## One stories file per component

`Button.stories.tsx` co-located with `Button.tsx`.

## Required stories per component

Every component must have, at minimum:

1. **Default** — the most common usage.
2. **AllVariants** — visual grid of every `variant` value (great for visual review).
3. **AllSizes** — visual grid of every `size` value.
4. **States** — disabled, loading, error, focused.
5. **Playground** — controls enabled for live tweaking.

Larger components add:
- Compositional stories (`InAForm`, `InACard`).
- Empty / Loading / Error / Long-content / RTL.

## CSF3 template

```tsx
import type { Meta, StoryObj } from '@storybook/react';
import { fn } from '@storybook/test';
import { Button } from './Button';

const meta = {
  title: 'Components/Button',
  component: Button,
  parameters: {
    layout: 'centered',
    docs: {
      description: {
        component: 'A primary call-to-action element. Use the most prominent button for the user’s next likely action.',
      },
    },
    a11y: { config: { rules: [/* per-component a11y rule overrides */] } },
  },
  tags: ['autodocs'],
  argTypes: {
    variant: {
      control: 'inline-radio',
      options: ['primary', 'secondary', 'ghost', 'danger'],
      description: 'Visual variant.',
      table: { defaultValue: { summary: 'primary' } },
    },
    size: {
      control: 'inline-radio',
      options: ['sm', 'md', 'lg'],
    },
    isLoading: { control: 'boolean' },
    onClick: { action: 'clicked' },
  },
  args: {
    onClick: fn(),
    variant: 'primary',
    size: 'md',
    children: 'Save changes',
  },
} satisfies Meta<typeof Button>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};

export const AllVariants: Story = {
  render: (args) => (
    <Stack direction="row" gap="md">
      <Button {...args} variant="primary">Primary</Button>
      <Button {...args} variant="secondary">Secondary</Button>
      <Button {...args} variant="ghost">Ghost</Button>
      <Button {...args} variant="danger">Danger</Button>
    </Stack>
  ),
};

export const Disabled: Story = { args: { disabled: true } };

export const Loading: Story = { args: { isLoading: true } };

export const WithIcon: Story = {
  args: { iconStart: <Icon name="plus" />, children: 'Add item' },
};
```

## Controls

- Every prop has an explicit `argTypes` entry with `description` and `control`.
- Hide props that aren't useful to play with (`argTypes.foo = { table: { disable: true } }`).
- Group with `table.category` ("Appearance", "Behavior", "Accessibility").

## Interactions

Use `play` functions to script user flows:

```tsx
export const SubmitsOnEnter: Story = {
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement);
    await userEvent.click(canvas.getByRole('textbox'));
    await userEvent.keyboard('John{Enter}');
    await expect(canvas.getByRole('alert')).toHaveTextContent(/welcome, john/i);
  },
};
```

These double as integration tests when run via `test-storybook`.

## Docs

- Each component package has an MDX overview page (`Button.mdx`) covering:
  - When to use
  - When not to use
  - Anatomy (annotated screenshot)
  - Variants and sizes
  - Behavior (keyboard, focus)
  - Do's and Don'ts
  - Related components
  - Migration notes (if applicable)

## Visual regression

- Stories are the unit of visual regression. Every story is a baseline.
- Add `parameters: { chromatic: { viewports: [320, 768, 1280] } }` to responsive components.
- Add `parameters: { chromatic: { modes: { light: { theme: 'light' }, dark: { theme: 'dark' } } } }` to themed components.

## A11y in Storybook

- The `addon-a11y` panel must show **no violations** for every story.
- For known false positives, document with a comment and add a story-level override.

## Drift checks

Cline must run these every time a component changes:

1. Did the prop API change? → Update story args and `argTypes`.
2. Did a variant get added? → Add it to `AllVariants`.
3. Did a state get added (loading, error)? → Add a dedicated story.
4. Did the prop description change in source? → Mirror in `argTypes.description`.

## Forbidden

- Stories that import test utilities and assertions outside `play`.
- Stories that mutate global state without `decorators` cleanup.
- Stories named `Test1`, `Test2`, etc.
- A `Default` story that uses non-default args (it becomes confusing in docs).
- Hidden `args: { children: undefined }` to remove children — use `argTypes.children = { control: false }` instead.
