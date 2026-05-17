# /skill-creator

Scaffold a new skill in `skills/<name>/`.

A skill is a **capability bundle**: a focused area of expertise, supporting templates, examples, and a runbook. Skills are referenced by workflows and rules — they package the *how*, while workflows package the *when*.

## When to make a skill vs a workflow vs a rule

| Need | Use |
| --- | --- |
| A reusable expertise area with assets (templates, examples) | **Skill** |
| A step-by-step procedure invoked on demand | **Workflow** |
| An always-on constraint | **Rule** |

A skill becomes the source of expertise that *multiple* workflows reach for. Example: `component-creator` is consumed by `/new-component`, `/migrate-component`, and `/refactor-component`.

## Inputs

- **Skill name** (kebab-case) — `chart-builder`, `data-table-designer`.
- **One-line purpose** — "Design and implement accessible data tables."
- **Inputs the skill expects** — what does an invocation need to know?
- **Outputs** — what does the skill produce?
- **Templates/examples to ship** — list (optional).

Ask for missing items via a single `AskUserQuestion` batch.

## Steps

### 1. Validate the name

- Kebab-case.
- No collision with existing skills.
- Concrete (`form-builder`, not `frontend-helper`).

### 2. Confirm the shape

Standard structure:

```
skills/<name>/
├── SKILL.md           # The runbook — required
├── templates/         # Boilerplate scaffolds — optional
├── examples/          # Reference implementations — optional
└── README.md          # If the skill is large and needs orientation
```

### 3. Write `SKILL.md`

```markdown
---
name: <name>
description: <One sentence that helps Cline decide when to apply this skill.>
when-to-use:
  - <Trigger 1>
  - <Trigger 2>
when-not-to-use:
  - <Anti-trigger>
related:
  rules: [<NN-name>, ...]
  workflows: [<name>, ...]
  skills: [<name>, ...]
---

# <Skill title>

## Overview

<2–3 paragraphs on the domain. Be opinionated.>

## Inputs

What this skill needs to know:

- **<input>** — <type / format / where to find it>.

## Outputs

What this skill produces:

- **<output>** — <description>.

## Runbook

### Step 1. <name>
<concrete action>.

### Step 2. <name>
<concrete action>.

## Patterns

### <Pattern name>
<When to use, code sketch.>

## Anti-patterns

- **<name>** — <why it's wrong, what to do instead>.

## Templates

- `templates/<file>.template` — <description>.

## Examples

- `examples/<file>` — <description>.

## Verification

Before reporting done, the consumer of this skill verifies:

- [ ] <check>
- [ ] <check>

## Extending

> **TODO(customize):** <how teams adapt this skill>.

## Related

- Rule: <links>
- Workflow: <links>
```

### 4. Build the templates directory

For each canonical artifact this skill produces, create a `.template` file in `templates/`.

Naming: `<purpose>.<ext>.template`. The `.template` suffix marks it as a Cline starting point — the workflow that consumes it strips the suffix.

Templates should:

- Be **minimal** — only what's universal. Variations belong in `examples/`.
- Use `<%= name %>`-style placeholders or plain markers like `<ComponentName>` consistently.
- Include the file's own conventions (imports, exports, comments).

### 5. Build the examples directory

For each meaningful variation, create a fully-fleshed reference implementation. Examples are read by Cline when the skill is invoked.

Examples should:

- Compile.
- Pass tests.
- Be small (≤ 200 lines) and self-contained.

### 6. Register

Add an entry to the **Skills** section of the project `README.md`.

> **TODO(customize):** If the team has a `docs/skills.md` registry, append.

### 7. Self-review

- [ ] `SKILL.md` has frontmatter with name, description, when-to-use.
- [ ] Runbook has concrete steps, not vague advice.
- [ ] At least one template if the skill produces files.
- [ ] At least one example if the skill is non-trivial.
- [ ] Cross-links to relevant rules and workflows.
- [ ] Customization markers in place.

### 8. Test

Invoke the skill from a workflow or directly in a prompt: "Use the `<name>` skill to do X." Observe whether Cline reaches for it and follows the runbook. Iterate.

## Anti-patterns

- **Skill that overlaps with another skill.** Merge or split clearly.
- **Skill with no runbook.** It's just documentation, not a skill.
- **Skill that hard-codes one company's design system.** Use `TODO(customize)` markers.
- **Skill that bundles a 500-line template.** Split — examples for variations, template for the universal core.
- **Skill named after a verb pair.** Use noun-based names (`form-builder` not `build-form`).

## Concrete example: creating a `data-table-designer` skill

1. Name: `data-table-designer`.
2. Purpose: "Design and implement accessible data tables with sorting, filtering, pagination, and selection."
3. Inputs: columns spec, data shape, pagination preference.
4. Outputs: a `<DataTable>` component with full a11y, virtualization for > 100 rows, story, tests.
5. Templates: `templates/data-table.tsx.template`, `templates/data-table.test.tsx.template`.
6. Examples: `examples/orders-table.tsx`, `examples/users-table-selectable.tsx`.
7. Runbook covers: schema design → columns config → virtualization decision → a11y guarantees (table semantics, sort announcement, row selection a11y) → tests.

After writing, invoke as part of `/new-component DataTable` and verify Cline reaches for the skill's runbook.
