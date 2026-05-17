# /add-story

Add or backfill Storybook coverage for a component to the standard described in `.clinerules/08-storybook-standards.md`.

## Inputs

- **Component path or name** — `Button`, `src/components/Card/Card.tsx`.
- (Optional) **Story types** — explicit list of stories to add. Default: full set.

## Steps

### 1. Read the component

- Identify all props, including their types, defaults, and JSDoc.
- Identify variants, sizes, and states.
- Identify compound sub-components (if any).
- Identify a11y considerations (roles, names).

### 2. Detect existing stories

- If `<Component>.stories.tsx` exists, **augment**; don't overwrite.
- Identify which standard stories are missing (`Default`, `AllVariants`, `AllSizes`, `States`, `Playground`).

### 3. Plan

State which stories will be added and what `argTypes` will be set, then ask the user to confirm if there's ambiguity (e.g., which variants to show).

### 4. Generate

```tsx
import type { Meta, StoryObj } from '@storybook/react';
import { fn } from '@storybook/test';
import { within, userEvent, expect } from '@storybook/test';
import { Stack } from '@yourco/ui';
import { Button } from './Button';

const meta = {
  title: 'Components/Button',
  component: Button,
  parameters: {
    layout: 'centered',
    docs: { description: { component: 'A primary call-to-action.' } },
  },
  tags: ['autodocs'],
  argTypes: {
    variant: { control: 'inline-radio', options: ['primary', 'secondary', 'ghost', 'danger'] },
    size: { control: 'inline-radio', options: ['sm', 'md', 'lg'] },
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

export const AllSizes: Story = {
  render: (args) => (
    <Stack direction="row" gap="md" align="center">
      <Button {...args} size="sm">Small</Button>
      <Button {...args} size="md">Medium</Button>
      <Button {...args} size="lg">Large</Button>
    </Stack>
  ),
};

export const Disabled: Story = { args: { disabled: true } };
export const Loading: Story = { args: { isLoading: true } };

export const WithIcon: Story = {
  args: {
    iconStart: <span aria-hidden>+</span>,
    children: 'Add item',
  },
};

export const InteractsOnClick: Story = {
  args: { onClick: fn() },
  play: async ({ canvasElement, args }) => {
    const canvas = within(canvasElement);
    await userEvent.click(canvas.getByRole('button', { name: /save changes/i }));
    await expect(args.onClick).toHaveBeenCalled();
  },
};
```

### 5. Drift check against props

For each prop in the component:

- Has an `argTypes` entry.
- Has a description.
- Has correct `control` type.
- Has a default in `args` (when applicable).

If the component adds a prop, the stories file must add a corresponding `argTypes` entry.

### 6. Add MDX docs (only for complex components)

For composite components (Compound, Polymorphic), add a `<Name>.mdx`:

```mdx
import { Meta, Canvas, Controls, Title, Subtitle, Description, Primary } from '@storybook/blocks';
import * as ButtonStories from './Button.stories';

<Meta of={ButtonStories} />

<Title />
<Subtitle />
<Description />

## When to use
- Primary user action on a screen.
- ...

## When not to use
- Navigation between pages (use `<Link>`).
- ...

<Primary />

## Variants
<Canvas of={ButtonStories.AllVariants} />

## Sizes
<Canvas of={ButtonStories.AllSizes} />

## Anatomy
[Annotated screenshot]

## Behavior
- Activated by Space or Enter when focused.
- ...

## Do
- Use one primary button per region.

## Don't
- Stack two primary buttons next to each other.

## Related components
- `<IconButton>` for icon-only triggers.
- `<Link>` for navigation.
```

### 7. Verify

- `pnpm storybook` builds.
- A11y addon clean for each story.
- Controls render and update the component.
- Visual review of each story.

### 8. Self-review

- [ ] Every variant has a story.
- [ ] Every state has a story.
- [ ] `Playground` story renders with editable controls.
- [ ] A11y addon: 0 violations.
- [ ] `tags: ['autodocs']` set.

## Related

- Rule: `.clinerules/08-storybook-standards.md`
- Skill: `skills/storybook-writer/SKILL.md`
- Template: `templates/component.stories.tsx.template`
