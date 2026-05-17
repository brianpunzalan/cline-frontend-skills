# Design System Overview

> **TODO(customize):** This is the single most important file to edit when adopting this toolkit. Everything downstream assumes the identity declared here.

## System identity

| Field | Value |
| --- | --- |
| Design system name | `<YourCo Design System>` |
| Current major version | `<1.x>` |
| Org-internal name | `@yourco/ui` |
| Token package | `@yourco/tokens` |
| Icon package | `@yourco/icons` |
| Storybook URL | `https://design.yourco.com` |
| Figma library | `<paste Figma library URL>` |
| Governance contact | `#design-system` on Slack |

## Stack assumptions

Unless overridden in a more specific rule, assume:

- **Framework:** React 18+ (function components only)
- **Language:** TypeScript strict mode
- **Styling:** CSS Modules with design tokens (CSS custom properties)
- **State:** Local state by default; Zustand for cross-cutting; TanStack Query for server state
- **Forms:** React Hook Form + Zod
- **Testing:** Vitest + React Testing Library + axe-core
- **Docs:** Storybook 7+ (CSF3)
- **Build:** Vite (apps) / tsup (packages)
- **Bundler analysis:** rollup-plugin-visualizer

If the user's repo uses a different stack, **detect from `package.json` first** before applying these defaults.

## Non-negotiables

The following are project-wide invariants. Treat any violation as a defect that must be fixed before completing work:

1. **No hard-coded design values.** Colors, spacing, radii, shadows, typography sizes — every visual property must reference a token. Hex codes (`#fff`), `rgb()`, `rgba()`, `hsl()`, raw pixels for spacing, magic numbers for `z-index`, and named CSS colors (`red`, `cornflowerblue`) are all violations.

2. **No re-implementation of primitives.** If the system exports `<Button>`, `<Stack>`, `<Box>`, `<Field>`, `<Text>`, `<Icon>`, you do not write a custom one. If a primitive is missing, file an issue against the system, do not work around it.

3. **No inaccessible HTML.** Interactive elements get the correct semantic tag (`button`, `a`, `select`, `input`) and meet WCAG 2.1 AA. No `<div onClick>`. No icon-only buttons without `aria-label`. No reliance on color alone.

4. **No drift between code, Storybook, and Figma.** When a prop changes, the story changes. When a Figma variant lands, the component gains the matching prop.

5. **No untyped public API.** Every exported component declares its props with TypeScript. Generic components use proper variance. `any` is a defect.

## Discovery — how Cline should locate the design system

Before generating UI code, Cline must:

1. Read `package.json` and identify the design-system package (matches `@yourco/ui` pattern, or any dependency tagged `"keywords": ["design-system"]`).
2. Read the design-system package's `package.json` `exports` field, or fall back to scanning `node_modules/@yourco/ui/dist/`.
3. List the available primitives and confirm the import path style (named exports vs default exports vs sub-paths).
4. Check for a `tokens.css`, `theme.ts`, or equivalent token surface — record where tokens live.
5. Confirm the styling solution by reading existing components for the dominant pattern.

If any of these steps fails, **stop and ask the user**. Do not guess.

## Cline-specific behavior

- When the user asks for "a component," default to the `/new-component` workflow.
- When the user asks for "a form," default to the `/new-form` workflow.
- When the user asks to "fix the UI" or "make this prettier," **first run `/audit-component` on the target file** before editing.
- When a rule conflicts with the user's explicit instruction, surface the conflict and ask. Do not silently override the rule.

## Customization markers

Search for `TODO(customize)` across this directory. Every marker is a line a team should review before adopting.
