# /new-compound-component

Scaffold a compound component (Tabs, Accordion, Menu, Listbox, Stepper, etc.) where a parent holds shared state and exposes sub-components.

## Inputs

- **Component name** — `Tabs`, `Accordion`, `Menu`.
- **Sub-parts** — typically `Root`, `Trigger`, `List`, `Item`, `Panel`, `Indicator`. Ask if unclear.
- **WAI-ARIA pattern** — match an APG pattern when applicable.

## Steps

### 1. Identify the APG pattern

Look up the relevant pattern on https://www.w3.org/WAI/ARIA/apg/patterns/ and read its keyboard interactions, roles, and properties. Reference it explicitly in the implementation comments (one line, the link).

### 2. Decide: hand-roll or wrap a headless primitive

| Pattern | Recommended approach |
| --- | --- |
| Tabs | DS primitive or `@radix-ui/react-tabs` |
| Accordion | DS primitive or `@radix-ui/react-accordion` |
| Menu (Dropdown) | `@radix-ui/react-dropdown-menu` |
| Listbox / Select | `@radix-ui/react-select` or `downshift` |
| Combobox | `downshift` |
| Dialog | DS primitive or `@radix-ui/react-dialog` |
| Popover | `@radix-ui/react-popover` |
| Tooltip | DS primitive or `@radix-ui/react-tooltip` |

Hand-roll only if no library covers the required behavior, and document why.

### 3. Scaffold

```
src/components/<Name>/
├── index.ts                 # Re-exports Root + sub-parts
├── <Name>.tsx               # Implementation
├── <Name>.context.ts        # Internal context + hook
├── <Name>.types.ts          # Public types
├── <Name>.module.css
├── <Name>.test.tsx
└── <Name>.stories.tsx
```

### 4. Implementation pattern

```tsx
// Tabs.context.ts
const TabsContext = createContext<TabsContextValue | null>(null);
export function useTabsContext(): TabsContextValue {
  const ctx = useContext(TabsContext);
  if (!ctx) throw new Error('<Tabs.Tab>, <Tabs.Panel>, etc. must be used within <Tabs>.');
  return ctx;
}

// Tabs.tsx
function TabsRoot({ defaultValue, value, onValueChange, children, ...rest }: TabsRootProps) {
  const [active, setActive] = useControllableState({ value, defaultValue, onChange: onValueChange });
  const id = useId();
  return (
    <TabsContext.Provider value={{ active, setActive, idBase: id }}>
      <div {...rest}>{children}</div>
    </TabsContext.Provider>
  );
}

function TabsList({ children, ...rest }: TabsListProps) {
  return <div role="tablist" {...rest}>{children}</div>;
}

function TabsTab({ value, children, ...rest }: TabsTabProps) {
  const { active, setActive, idBase } = useTabsContext();
  const selected = active === value;
  return (
    <button
      role="tab"
      type="button"
      id={`${idBase}-tab-${value}`}
      aria-selected={selected}
      aria-controls={`${idBase}-panel-${value}`}
      tabIndex={selected ? 0 : -1}
      onClick={() => setActive(value)}
      onKeyDown={/* arrow navigation */}
      {...rest}
    >
      {children}
    </button>
  );
}

// ...

export const Tabs = Object.assign(TabsRoot, {
  List: TabsList,
  Tab: TabsTab,
  Panel: TabsPanel,
});
```

### 5. Compound-specific guarantees

- Sub-components throw outside the Provider — never silently render unstyled.
- Sub-components are attached via `Object.assign(Root, { ... })` for dot-notation usage.
- Both controlled and uncontrolled modes work via `useControllableState`.
- `useId` generates a stable base ID for ARIA relationships.
- Keyboard interactions follow the APG pattern (arrows, Home, End).
- Focus management uses roving tabindex (single tab stop into the widget).

### 6. Tests

Beyond the standard component tests, add:

- Sub-components throw outside the root (assert the thrown error).
- Keyboard navigation visits each tab/item in order; Home/End jump to first/last.
- Selecting via Enter and Space both work.
- Tab order: into the widget, then out — not through every tab.
- A11y attributes: `role="tablist"`, `role="tab"`, `role="tabpanel"`, `aria-selected`, `aria-controls`, `aria-labelledby`.

### 7. Storybook

- A `Default` story with three tabs.
- A `Controlled` story driven by external state.
- A `WithIcons` story.
- A `Vertical` story (if the pattern supports it).
- An `Overflow` story (many tabs) — shows how the system handles it.

### 8. Self-review

- [ ] APG pattern referenced in code comment.
- [ ] Controlled + uncontrolled both tested.
- [ ] Keyboard interactions match APG (arrows, Home, End, roving tabindex).
- [ ] `axe` clean.
- [ ] No prop drilling — sub-components consume Context.

## Related

- Rule: `.clinerules/05-component-patterns.md` (compound section)
- Skill: `skills/component-creator/SKILL.md`
- APG: https://www.w3.org/WAI/ARIA/apg/patterns/
