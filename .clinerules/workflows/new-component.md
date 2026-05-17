# /new-component

Scaffold a new design-system-compliant React component with tokens, types, story, and tests.

## Inputs

- **Component name** (PascalCase) — `Button`, `OrderTable`, `ConfirmDialog`.
- **Element category** (optional) — primitive, composite, layout, feedback, navigation, form-input, overlay.
- **Variants** (optional) — if known: `primary | secondary | ghost | danger`.

If the user only provides the name, ask for the missing context **once** (a single multi-question batch).

## Steps

### 1. Reconnaissance

- Detect the design system package and confirm import path (see `.clinerules/00-design-system-overview.md`).
- List sibling components in `src/components/` to match the existing folder convention.
- Read `package.json` for testing/styling stack — adapt scaffolding accordingly.
- Search Storybook (`*.stories.tsx`) for the closest existing component as a structural reference.

### 2. Plan (write inline, don't create a file)

Briefly state:

- Folder location.
- File list to create.
- Underlying HTML element.
- Variants/sizes/states.
- Compound parts (if any).
- A11y considerations (role, name, keyboard).
- Tokens consumed.

### 3. Scaffold

Create:

```
src/components/<Name>/
├── index.ts
├── <Name>.tsx
├── <Name>.module.css
├── <Name>.test.tsx
├── <Name>.stories.tsx
└── <Name>.mdx           # only for complex components
```

Use the templates in `/templates/` as the starting point, **never** copy verbatim — adapt to the component's needs.

### 4. Implementation guarantees

The generated component must:

- Be a function component with `React.forwardRef` if it wraps an interactive element.
- Have strict TypeScript types intersected with the underlying HTML attributes.
- Use `clsx` for class composition.
- Consume **only tokens** for visual properties.
- Accept and forward `className`, `style`, `ref`, and HTML attributes.
- Have an accessible name source (children, `aria-label`, or `aria-labelledby`).
- Honor keyboard interaction expectations for its role (button → Space/Enter, dialog → Esc, etc.).
- Honor `prefers-reduced-motion`.

### 5. Storybook

Generate stories per `.clinerules/08-storybook-standards.md`:

- `Default`, `AllVariants`, `AllSizes`, `States`, `Playground`.
- A11y addon clean.
- `tags: ['autodocs']`.

### 6. Tests

Generate tests per `.clinerules/07-testing-standards.md`:

- Renders with default props.
- Each variant produces the expected visual change (verified via role/class).
- Mouse + keyboard activation paths.
- Each state reachable and announced.
- `axe` audit clean.

### 7. Self-review

Before reporting done:

- [ ] Run `pnpm typecheck` (or equivalent) and resolve issues.
- [ ] Run `pnpm test src/components/<Name>` and resolve failures.
- [ ] Run `pnpm lint --fix src/components/<Name>`.
- [ ] Run the `/audit-component <Name>` workflow as a final check.

### 8. Report

In the final reply, include:

- Component path.
- Stories visible at `/?path=/docs/components-<name>--docs` (Storybook URL).
- Token list consumed.
- A11y guarantees met (role, name, keyboard, focus).
- Any open questions for design.

## Edge cases

- **Name collides with existing** — stop and ask whether to rename or to extend.
- **Element category unclear** — default to "primitive" and document the inferred role.
- **DS exports an equivalent** — stop and ask why the user wants a new one instead of using the existing.
- **Variants imply a new token color** — flag for design review; **do not** invent a new token.

## Related

- Skill: `skills/component-creator/SKILL.md`
- Templates: `templates/component.tsx.template`, etc.
- Rules: `00`, `01`, `02`, `03`, `04`, `05`, `06`, `07`, `08`.
