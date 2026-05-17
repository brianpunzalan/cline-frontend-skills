# Cline Frontend Skills — Enterprise React Design System Toolkit

A batteries-included toolkit that extends [Cline](https://github.com/cline/cline) for React Frontend Engineers building UI against an enterprise Design System.

It ships **Rules**, **Workflows**, **Skills**, **Hooks**, and **Templates** that bake design-system compliance, accessibility, testing, and token discipline directly into the day-to-day coding loop — and a set of **creators** so any team can extend the toolkit to fit their own design system.

---

## Why this exists

Most design-system bugs are not bugs of intent — they are bugs of speed:

- A hard-coded `#0066ff` instead of `var(--color-action-primary)`.
- A `<div onClick>` instead of `<Button>`.
- A Storybook story that drifts from the prop API.
- A new component that re-implements `Stack`, `Box`, or `Field` from scratch.
- A `padding: 14px` that quietly breaks the 4-point grid.

Cline can avoid all of these — but only if it knows the rules of *your* system. This toolkit is the connective tissue.

---

## Anatomy of the toolkit

| Layer | What it is | Lives in | Invoked by |
| --- | --- | --- | --- |
| **Rules** | Always-on instructions to Cline. Compliance constraints, naming, conventions. | `.clinerules/*.md` | Auto-loaded |
| **Workflows** | Multi-step procedures invoked on demand. | `.clinerules/workflows/*.md` | `/workflow-name` |
| **Skills** | Focused capability bundles with templates, examples, and runbooks. | `skills/<name>/SKILL.md` | Referenced from rules/workflows |
| **Hooks** | Shell scripts that fire on tool-call lifecycle events. | `hooks/<event>/*.sh` | `.cline/config.json` |
| **Templates** | Boilerplate scaffolds for components, stories, tests, hooks. | `templates/*.template` | Used by workflows & skills |

### Decision tree — which layer should I use?

```
Need it to always be true?          → Rule
Need a step-by-step procedure?      → Workflow
Need reusable expertise + assets?   → Skill
Need to run on every file save?     → Hook
Need a starting file?               → Template
```

---

## Quick start

1. **Drop the toolkit into your repo**

   ```bash
   git clone https://github.com/<your-org>/cline-frontend-skills .cline-frontend-skills
   cp -r .cline-frontend-skills/.clinerules .
   cp -r .cline-frontend-skills/skills .
   cp -r .cline-frontend-skills/hooks .
   cp -r .cline-frontend-skills/templates .
   cp .cline-frontend-skills/.cline/config.example.json .cline/config.json
   ```

2. **Configure your design system identity**

   Edit `.clinerules/00-design-system-overview.md` and fill in:
   - Design system name and version
   - Package import paths (`@yourco/ui`, `@yourco/tokens`, etc.)
   - Storybook URL
   - Figma library URL
   - Token namespace (`--color-`, `$color-`, `theme.colors.*`, etc.)

3. **Enable hooks** (optional but recommended)

   ```bash
   chmod +x hooks/**/*.sh
   ```

4. **Try a workflow**

   In Cline, type `/new-component Button` — you'll be guided through a token-aware, a11y-checked, Storybook-documented component scaffold.

---

## What's included out of the box

### Rules (`.clinerules/`)
- **00-design-system-overview.md** — System identity, package paths, governance
- **01-react-conventions.md** — Function components, hook rules, composition
- **02-typescript-conventions.md** — Strict types, prop API patterns, generics
- **03-accessibility-wcag.md** — WCAG 2.1 AA requirements, ARIA, keyboard
- **04-design-tokens.md** — Token-only colors, spacing, typography
- **05-component-patterns.md** — Compound, polymorphic, controlled vs uncontrolled
- **06-styling-conventions.md** — Styling solution, theming, dark mode
- **07-testing-standards.md** — Unit, integration, visual regression
- **08-storybook-standards.md** — Stories, args, controls, MDX docs
- **09-performance-budgets.md** — Bundle size, memo, code-splitting
- **10-i18n-l10n.md** — Translation keys, RTL, locale formatting
- **11-state-management.md** — Local, lifted, server, global decisions
- **12-forms-validation.md** — Form library, validation, error UX

### Workflows (`.clinerules/workflows/`)
- `/new-component` — Scaffold a new component (token-aware, a11y, story, tests)
- `/new-compound-component` — Compound pattern (Tabs, Menu, Accordion, etc.)
- `/new-form` — Form with validation and accessible errors
- `/new-page` — Route-level scaffolding with layouts and data loading
- `/migrate-component` — Migrate a legacy component to the design system
- `/audit-component` — Compliance audit on an existing component
- `/audit-accessibility` — A11y audit and fix
- `/audit-design-tokens` — Hunt down hard-coded values
- `/audit-performance` — Find re-render and bundle bloat
- `/add-story` — Add or backfill Storybook coverage
- `/add-tests` — Add or backfill RTL/Vitest coverage
- `/refactor-component` — Apply DS patterns to existing code
- `/design-review` — Run a pre-PR design review pass
- `/figma-to-component` — Translate a Figma frame into a component spec
- `/workflow-creator` — Create a new workflow
- `/rule-creator` — Create a new rule
- `/skill-creator` — Create a new skill
- `/hook-creator` — Create a new hook

### Skills (`skills/`)
- **component-creator/** — React component scaffolding from spec
- **a11y-auditor/** — WCAG 2.1 AA audit with concrete fixes
- **design-token-mapper/** — Resolves design intent → token name
- **storybook-writer/** — CSF3 stories with controls and a11y addon
- **component-tester/** — RTL + Vitest patterns for accessible queries
- **form-builder/** — Forms with validation, error UX, autofill, RHF/Zod
- **theme-customizer/** — Theme switching, dark mode, brand variants
- **performance-optimizer/** — React profiling and bundle analysis
- **design-system-migrator/** — Bulk migration patterns for legacy code
- **i18n-setup/** — i18next/FormatJS integration patterns
- **visual-regression-tester/** — Chromatic / Playwright visual tests
- **skill-creator/** — Meta-skill: bootstrap a new skill

### Hooks (`hooks/`)
- **pre-tool-use/validate-component-path.sh** — Enforce folder conventions
- **pre-tool-use/check-design-token-violations.sh** — Reject hex/rgb literals
- **pre-tool-use/enforce-import-rules.sh** — Block deep imports into private internals
- **post-tool-use/format-on-save.sh** — Run prettier / eslint --fix
- **post-tool-use/auto-generate-story-stub.sh** — Story stub when a `.tsx` lands
- **post-tool-use/auto-generate-test-stub.sh** — Test stub when a `.tsx` lands
- **post-tool-use/a11y-scan.sh** — `axe`/`pa11y` on changed files
- **post-tool-use/token-lint.sh** — Run `stylelint` token rules
- **stop/final-design-system-check.sh** — End-of-task compliance summary
- **user-prompt-submit/inject-design-context.sh** — Inject system context

### Templates (`templates/`)
- `component.tsx.template`
- `component.test.tsx.template`
- `component.stories.tsx.template`
- `component.module.css.template`
- `compound-component.tsx.template`
- `form.tsx.template`
- `hook.ts.template`
- `index.ts.template`

---

## Extending the toolkit

This toolkit is **deliberately editable**. Your design system is unique — your tooling should be too.

| To add a... | Run | Or edit |
| --- | --- | --- |
| Rule | `/rule-creator` | `.clinerules/NN-name.md` |
| Workflow | `/workflow-creator` | `.clinerules/workflows/name.md` |
| Skill | `/skill-creator` | `skills/<name>/SKILL.md` |
| Hook | `/hook-creator` | `hooks/<event>/name.sh` |
| Template | (none — just add the file) | `templates/name.template` |

Each creator walks you through the metadata, structure, and best-practice checklist. They write the file in the right location and register it where Cline can discover it.

See [`docs/extending.md`](./docs/extending.md) for the long-form guide.

---

## Repository layout

```
.
├── README.md                          # You are here
├── .clinerules/                       # Always-on rules
│   ├── 00-design-system-overview.md
│   ├── 01-react-conventions.md
│   ├── ...
│   └── workflows/                     # Slash-command workflows
│       ├── new-component.md
│       └── ...
├── skills/                            # Capability bundles
│   ├── component-creator/
│   │   ├── SKILL.md
│   │   ├── templates/
│   │   └── examples/
│   └── ...
├── hooks/                             # Lifecycle hooks
│   ├── pre-tool-use/
│   ├── post-tool-use/
│   ├── stop/
│   └── user-prompt-submit/
├── templates/                         # File scaffolds
└── .cline/
    ├── config.json                    # Hook registration
    └── config.example.json
```

---

## Customizing for your design system

The toolkit is designed to be **forked, not used verbatim**. Customizable hot-spots:

1. **`.clinerules/00-design-system-overview.md`** — system identity. Edit first.
2. **`.clinerules/04-design-tokens.md`** — token naming convention.
3. **`.clinerules/06-styling-conventions.md`** — CSS Modules vs Tailwind vs Vanilla Extract.
4. **`hooks/pre-tool-use/check-design-token-violations.sh`** — your regex.
5. **`templates/component.tsx.template`** — your default component shape.

Search the codebase for `TODO(customize)` markers — those are the lines that should change per company.

---

## License

MIT — fork, extend, ship.
