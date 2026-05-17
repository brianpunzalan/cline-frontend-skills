# Skills

Skills are **capability bundles**: a focused area of expertise, supporting templates, examples, and a runbook. Each skill is self-contained and can be referenced from rules and workflows.

## Available skills

| Skill | Purpose |
| --- | --- |
| [`component-creator/`](./component-creator) | Scaffold accessible, token-compliant React components. |
| [`a11y-auditor/`](./a11y-auditor) | Audit components for WCAG 2.1 AA compliance and recommend fixes. |
| [`design-token-mapper/`](./design-token-mapper) | Translate design intent to token names; flag missing tokens. |
| [`storybook-writer/`](./storybook-writer) | Author CSF3 stories with controls, a11y, and play functions. |
| [`component-tester/`](./component-tester) | Write RTL + Vitest tests using accessible queries. |
| [`form-builder/`](./form-builder) | Build forms with RHF + Zod, complete a11y, and error UX. |
| [`theme-customizer/`](./theme-customizer) | Author themes (light/dark/brand) over a token contract. |
| [`performance-optimizer/`](./performance-optimizer) | Diagnose re-render, bundle, and runtime perf issues. |
| [`design-system-migrator/`](./design-system-migrator) | Bulk migrate legacy components to the design system. |
| [`i18n-setup/`](./i18n-setup) | Wire i18next/react-intl, RTL, ICU plurals, locale formatting. |
| [`visual-regression-tester/`](./visual-regression-tester) | Set up and maintain visual snapshot tests. |
| [`skill-creator/`](./skill-creator) | Meta-skill: scaffold a new skill. |

## Anatomy of a skill

```
skills/<name>/
├── SKILL.md           # Frontmatter + runbook (required)
├── templates/         # Boilerplate scaffolds
├── examples/          # Reference implementations
└── README.md          # Orientation (if the skill is large)
```

## How Cline uses skills

Workflows and rules **reference** skills. When a workflow says "use the component-creator skill," Cline reads `skills/component-creator/SKILL.md`, consults its templates and examples, and applies its runbook.

A skill's `SKILL.md` is short (≤ 500 lines). Its templates are concrete files. Its examples are working implementations that compile and pass tests.

## Adding a new skill

Run `/skill-creator` or read `.clinerules/workflows/skill-creator.md`. Treat skills as composable units of expertise — small, focused, with clear inputs and outputs.
