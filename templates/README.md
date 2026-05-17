# Templates

File scaffolds used by workflows and skills. Markers are substituted at scaffold time.

## Naming

- `<purpose>.<ext>.template` — universal across all teams.
- Markers: `__COMPONENT_NAME__`, `__COMPONENT_PATH__`, `__FORM_NAME__`, `__HOOK_NAME__`.

## Provided templates

| Template | Used by |
| --- | --- |
| `component.tsx.template` | `/new-component`, `skills/component-creator` |
| `component.module.css.template` | `/new-component` |
| `component.test.tsx.template` | `/new-component`, `/add-tests`, `skills/component-tester` |
| `component.stories.tsx.template` | `/new-component`, `/add-story`, `skills/storybook-writer` |
| `compound-component.tsx.template` | `/new-compound-component` |
| `polymorphic-component.tsx.template` | `skills/component-creator` |
| `form.tsx.template` | `/new-form`, `skills/form-builder` |
| `zod-schema.ts.template` | `/new-form` |
| `hook.ts.template` | custom-hook scaffolding |
| `index.ts.template` | re-export shim |

## Customizing

Templates are meant to be edited. Adapt them to your DS:

- **Imports** — point at `@yourco/ui`, `@yourco/icons`, etc.
- **Default styling** — switch to Tailwind / Vanilla Extract if that's the team standard.
- **House patterns** — preload your analytics hook, your feature-flag wrapper, etc.

Run `/new-component` after editing to confirm the templates produce the output you expect.
