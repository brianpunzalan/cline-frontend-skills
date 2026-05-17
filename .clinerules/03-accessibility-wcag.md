# Accessibility — WCAG 2.1 AA

Accessibility is a contract, not a polish step. Every change ships with the same level of accessibility care as a feature flag or a security review.

## Conformance target

- **WCAG 2.1, Level AA** as a hard floor.
- AAA where reasonable (color contrast, prefer-reduced-motion respected).
- VPAT / accessibility statement maintained at the application level.

## Mental model — POUR

Every UI must be:

- **Perceivable** — content reaches users via multiple senses (visual + textual + structural).
- **Operable** — every interaction works via keyboard alone.
- **Understandable** — labels, errors, and content are clear and predictable.
- **Robust** — accessible name, role, state via semantic HTML + ARIA as last resort.

## Semantic HTML first

ARIA is a polyfill — semantic HTML is the source of truth.

| Need | Use | Not |
| --- | --- | --- |
| Click target with action | `<button type="button">` | `<div onClick>` |
| Navigation target | `<a href>` (or router `<Link>`) | `<button>` that calls `navigate()` |
| Form input | `<input>` + `<label>` | `<div contentEditable>` |
| Toggle on/off | `<input type="checkbox">` or `<button aria-pressed>` | `<div onClick>` toggling a CSS class |
| Disclosure / accordion | `<button aria-expanded>` + region | unlabeled toggle |
| Group of options | `<fieldset><legend>` + `<input type="radio">` | divs with click handlers |
| Modal dialog | `<dialog>` or `role="dialog" aria-modal` + focus trap | floating div over content |

## Accessible name — every interactive element has one

A button with only an icon **must** have an `aria-label`:

```tsx
<IconButton aria-label="Close dialog" icon={<X />} />
```

Calculation priority Cline must respect:
1. `aria-labelledby`
2. `aria-label`
3. The element's text content
4. `<label for>` (form inputs)
5. `title` (avoid — last resort)

If a Cline-generated interactive element has no name from sources 1–4, it is a **defect** and must be fixed.

## Keyboard support

- **Tab order** is logical and matches visual order. If they disagree, the visual order is the bug.
- **No keyboard trap** unless intentional (modal, combobox).
- **Focus visible** — never set `outline: none` without providing a custom, contrast-passing focus ring.
- **`Esc` closes** dismissable surfaces (modal, popover, drawer, menu).
- **`Enter` activates** the default action of a form.
- **Arrow keys** for composite widgets (tabs, menu, listbox, radiogroup, slider).
- **Roving tabindex** for list-shaped widgets so the group is a single tab stop.

## Focus management

- When opening a modal/popover: move focus to the first focusable element or the dialog itself.
- When closing: return focus to the trigger.
- After async actions that change context: announce via a polite live region; don't yank focus.

## ARIA — last resort and use correctly

- Don't add `role="button"` to a `<div>`. Use a `<button>`.
- `aria-label` overrides text content for assistive tech — only override when the visible text is misleading.
- Use `aria-describedby` to associate help text and errors with inputs.
- `aria-live="polite"` for status, `aria-live="assertive"` only for errors that demand interruption.
- `aria-hidden="true"` on **purely decorative** content. Never on focusable elements.

## Color and contrast

- Text 4.5:1 contrast against background (3:1 for large text).
- Interactive controls' boundaries 3:1 against adjacent colors.
- **Never use color alone** to communicate. Pair with icon, label, or pattern.
- Respect `prefers-color-scheme` and `prefers-contrast`.

## Motion

- Respect `prefers-reduced-motion: reduce` — disable animations except those that convey state change.
- Auto-playing motion longer than 5 seconds must offer a pause control.
- No flashing more than 3 times per second.

## Forms

- Every input has a visible `<label>`. Placeholder is **not** a label.
- Errors are announced via `aria-describedby` and a live region.
- Required fields are marked with `aria-required` and visually.
- Group related inputs in a `<fieldset>` with `<legend>`.
- Validation messages are specific and offer remediation ("Use 8+ characters, including a number").

## Tables

- `<th scope="col">` and `<th scope="row">` always set.
- `<caption>` describes the table's purpose.
- Avoid tables for layout.

## Images

- Decorative: `alt=""`.
- Functional (e.g. logo that links home): `alt="<destination>"`.
- Informational: `alt` describes the information conveyed.
- Complex (charts, diagrams): short `alt` + longer description via `aria-describedby`.

## Testing requirements

Every component PR must pass:

- `@axe-core/react` clean in dev mode.
- `jest-axe` / `vitest-axe` in component tests.
- Manual keyboard traversal (Tab, Shift+Tab, Arrow, Enter, Space, Esc).
- Manual screen-reader smoke test for new patterns (VoiceOver / NVDA).

## Patterns to lean on

Use the WAI-ARIA Authoring Practices (APG) for non-trivial widgets:
- Combobox: https://www.w3.org/WAI/ARIA/apg/patterns/combobox/
- Dialog (Modal): https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/
- Menu: https://www.w3.org/WAI/ARIA/apg/patterns/menu/
- Tabs: https://www.w3.org/WAI/ARIA/apg/patterns/tabs/
- Tooltip: https://www.w3.org/WAI/ARIA/apg/patterns/tooltip/
- Treeview: https://www.w3.org/WAI/ARIA/apg/patterns/treeview/

Reference these by name when generating these widgets. If the DS already exports a primitive, prefer that — never re-implement APG patterns from scratch.
