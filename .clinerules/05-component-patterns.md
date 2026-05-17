# Component Patterns

A vocabulary of patterns Cline should reach for, and the rules that govern them.

## Pattern selection cheatsheet

| Problem | Pattern |
| --- | --- |
| One element, many style variants | Variant prop with discriminated union |
| Parent owns state, children render | Compound components + Context |
| Caller chooses the underlying tag | Polymorphic `as` prop |
| Render whatever you give me | Children-as-render-prop or slot |
| Modal/Popover/Dropdown chrome | Headless primitive + portal |
| Different layouts at different breakpoints | Container queries first, media queries second |
| Long lists | Virtualized list (`@tanstack/react-virtual`) |
| Reorder | `dnd-kit` (the DS likely re-exports this) |

## 1. Compound components

Use when a parent holds shared state and children are tightly coupled to it.

```tsx
// Public usage
<Tabs defaultValue="overview">
  <Tabs.List>
    <Tabs.Tab value="overview">Overview</Tabs.Tab>
    <Tabs.Tab value="activity">Activity</Tabs.Tab>
  </Tabs.List>
  <Tabs.Panel value="overview">...</Tabs.Panel>
  <Tabs.Panel value="activity">...</Tabs.Panel>
</Tabs>
```

Implementation rules:
- Parent owns the Context.
- Sub-components subscribe via a private `useTabsContext()` that throws outside the Provider.
- Children are loosely typed (`React.ReactNode`); type safety comes from runtime context.
- Sub-components attach via `Tabs.List = TabsList` after declaration, *not* nested inside the parent body.

## 2. Polymorphic components

Use when the same visual primitive serves multiple semantic roles.

```tsx
<Text as="h1" size="lg">Title</Text>
<Text as="p" size="md">Body</Text>
<Text as="span" size="sm" color="muted">Caption</Text>
```

Rules:
- `as` defaults to a sensible element (`span` for `Text`, `div` for `Box`).
- Forward all HTML attributes of the chosen element via `React.ComponentPropsWithoutRef<E>`.
- Forward refs with `React.forwardRef` + `PolymorphicRef<E>`.
- Don't accept arbitrary `style` for color/spacing — use props that map to tokens.

## 3. Headless / Render-prop primitives

Use for behavior-heavy components where consumers need full control of markup (autocomplete, virtualization, focus management).

```tsx
<useCombobox>
  {({ getInputProps, getItemProps, isOpen, items }) => (
    <Stack>
      <Input {...getInputProps()} />
      {isOpen && <Listbox>{items.map((item, i) => <Option {...getItemProps({ item, index: i })} />)}</Listbox>}
    </Stack>
  )}
</useCombobox>
```

Prefer existing libraries (`downshift`, `radix-ui/react-*`, `@floating-ui/react`) over hand-rolled headless primitives.

## 4. Slot pattern

For one well-known role inside a component (e.g., `iconStart` in a Button):

```tsx
<Button iconStart={<Icon name="plus" />} variant="primary">Add item</Button>
```

For multiple slots, prefer the compound pattern.

## 5. Controlled / Uncontrolled

Every form-input-like component supports both:

```tsx
// Controlled
<Toggle checked={isOn} onChange={setOn} />

// Uncontrolled
<Toggle defaultChecked={false} onChange={(next) => analytics.track('toggled', next)} />
```

Use the `useControllableState` hook pattern internally:

```ts
const [value, setValue] = useControllableState({
  value: controlledValue,
  defaultValue,
  onChange,
});
```

## 6. Variant API

Use a single `variant` prop for **mutually exclusive** visual modes. Use independent props for **orthogonal** modifiers.

```tsx
<Alert variant="info" dismissible /> // ✅ variant = mode, dismissible = orthogonal
<Alert variant="info-dismissible" /> // ❌ overloaded variant
```

Implementation with `cva` / `tv` (recommended):

```ts
import { cva } from 'class-variance-authority';

export const alert = cva('alert', {
  variants: {
    variant: {
      info: 'alert--info',
      success: 'alert--success',
      warning: 'alert--warning',
      danger: 'alert--danger',
    },
    size: { sm: 'alert--sm', md: 'alert--md' },
  },
  defaultVariants: { variant: 'info', size: 'md' },
});
```

## 7. Forward props vs. consume props

A component must decide: do I **consume** unknown HTML props (and apply them to my root), or do I **forbid** them?

Rule: **consume by default** for leaf primitives (`Box`, `Button`, `Input`); **forbid** for high-level composed components (`UserCard`, `OrderSummary`).

When consuming:

```tsx
function Box({ as: Tag = 'div', className, style, ...rest }: BoxProps) {
  return <Tag className={clsx('box', className)} style={style} {...rest} />;
}
```

When forbidding:

```tsx
type UserCardProps = { user: User }; // no HTMLAttributes intersection
```

## 8. Imperative APIs via `useImperativeHandle`

Only for *deliberate* imperative actions that can't be modeled declaratively:

```tsx
const ref = useRef<DialogHandle>(null);
ref.current?.open();
```

Define a tight interface:

```ts
export interface DialogHandle {
  open(): void;
  close(): void;
  focus(): void;
}
```

Don't expose internals (state setters, raw DOM nodes) unless absolutely necessary.

## 9. Anti-patterns

- **Prop drilling 3+ levels deep** → use Context.
- **Boolean explosion** (`isPrimary`, `isSecondary`, `isGhost`, `isDanger`) → use `variant`.
- **`renderFoo` / `renderBar` props** when slots/children would do → use children.
- **`children` typed as `string`** when it could be `ReactNode` — unnecessary restriction.
- **`React.cloneElement` to inject props into children** — fragile, use Context.
- **Conditional hooks** — refactor so the hook is always called.
- **Implicit ordering of children** (e.g., "the first child is the icon") — use named slots or compound components.
- **Side effects in render** — move to `useEffect` or event handlers.
