---
name: skill-creator
description: Meta-skill to scaffold a new skill in skills/<name>/ with frontmatter, runbook, templates, and examples.
when-to-use:
  - The user wants to add a new capability bundle (skill) to the toolkit.
  - The /skill-creator workflow is running.
when-not-to-use:
  - The user wants to add a one-off command — that's a workflow.
  - The user wants an always-on constraint — that's a rule.
  - The user wants automation on lifecycle events — that's a hook.
related:
  rules: []
  workflows: [skill-creator, workflow-creator, rule-creator, hook-creator]
  skills: []
---

# Skill Creator (meta)

## Overview

Bootstraps a new skill. The output is a working `skills/<name>/SKILL.md` plus optional `templates/` and `examples/` directories, registered in the project's skill index.

This is the skill that makes the toolkit extensible. Use it when you find yourself reaching for the same pattern repeatedly in different workflows.

## Inputs

- **Name** (kebab-case) — `chart-builder`, `data-table-designer`.
- **One-line description** — "What does Cline gain by having this skill?"
- **When-to-use triggers** — concrete situations.
- **When-not-to-use triggers** — concrete anti-situations.
- **Inputs the skill expects** — what does an invocation need to know?
- **Outputs the skill produces** — files? a report?
- **Templates to ship** — list of `.template` files.
- **Examples to ship** — list of working reference files.

If most are missing, ask via a single `AskUserQuestion` batch.

## Outputs

```
skills/<name>/
├── SKILL.md         # required
├── templates/       # optional
├── examples/        # optional
└── README.md        # only if the skill is large
```

Plus an entry in `skills/README.md` and the root `README.md`.

## Runbook

### Step 1. Validate the name

- Kebab-case.
- No collision with an existing skill (`ls skills/`).
- Noun-based (`form-builder`, not `build-form`).
- Concrete enough that the use case is obvious from the name.

### Step 2. Decide whether it should be a skill

A skill is the right shape when:

- The expertise is **reusable across multiple workflows or rules**.
- It produces **artifacts** (files, reports) that have a consistent shape.
- It has **patterns** and **anti-patterns** worth packaging.

If it's a single procedure called from one place → it's a workflow.
If it's a constraint → it's a rule.
If it's mechanical → it's a hook.

### Step 3. Draft the frontmatter

```yaml
---
name: <name>
description: <one sentence: capability + scope>
when-to-use:
  - <trigger 1>
  - <trigger 2>
when-not-to-use:
  - <anti-trigger>
related:
  rules: [<NN-name>, ...]
  workflows: [<name>, ...]
  skills: [<name>, ...]
---
```

### Step 4. Draft `SKILL.md`

Standard sections (in order):

```markdown
# <Skill Title>

## Overview
<2–3 paragraphs. Opinionated. What this skill stands for.>

## Inputs
<Table of expected inputs.>

## Outputs
<What artifacts the skill produces.>

## Runbook
### Step 1. ...
### Step 2. ...

## Patterns
### Pattern: <name>
<When + code sketch.>

## Anti-patterns
- **<name>** — <why bad + alternative>

## Templates
- `templates/<file>.template` — <description>

## Examples
- `examples/<file>` — <description>

## Verification
- [ ] <check>

## Extending
> **TODO(customize):** <how teams adapt this skill>

## Related
<Cross-links.>
```

### Step 5. Build templates

Templates live in `templates/` within the skill. Conventions:

- Use the `.template` suffix so they're visibly placeholders.
- Use consistent marker syntax for substitution (`<%= name %>` or `<Name>`).
- Comment the file with what the template is for.

Templates should be:

- **Minimal** — only what's universal to every output.
- **Tested** — fill in the placeholders manually once and verify the output compiles.

### Step 6. Build examples

Examples live in `examples/`. Each is a **complete working implementation** of one variation.

- Compile.
- Pass tests if applicable.
- ≤ 200 lines each.

### Step 7. Register

Append to `skills/README.md`:

```markdown
| [`<name>/`](./<name>) | <one-line purpose> |
```

Append to the root `README.md` Skills section.

### Step 8. Test the skill

In a separate conversation:

> "Use the `<name>` skill to do X."

Observe whether Cline reads `SKILL.md` and produces output matching the runbook. Iterate.

### Step 9. Document with a real-world example

The first time the skill is used in production, capture:

- The prompt that invoked it.
- The output.
- Any deviations from the runbook.

Use this to refine the skill. Add as an example.

### Step 10. Self-review

- [ ] Frontmatter has `name`, `description`, `when-to-use`, `when-not-to-use`.
- [ ] `description` is one sentence and useful.
- [ ] Runbook has concrete steps, not vague advice.
- [ ] At least one template or example if the skill produces files.
- [ ] Verification checklist is non-empty.
- [ ] Cross-links populated.
- [ ] Registered in `skills/README.md` and root `README.md`.

## Anti-patterns

- **Skill that overlaps with another.** Either merge or split clearly.
- **Skill named after a verb pair.** Use noun-based names.
- **Skill with no runbook.** It's documentation, not a skill.
- **Skill that hard-codes one team's setup.** Use `TODO(customize)` markers.
- **Skill too broad** (`frontend-helper`). Be specific (`form-builder`, `data-table-designer`).
- **Skill too narrow** (`button-primary-creator`). Generalize to the family.

## Templates

- `templates/SKILL.md.template`

## Examples

- See any of the other skills in `skills/` — they all follow this template.

## Verification

- [ ] New skill compiles its examples.
- [ ] Templates produce valid output when manually filled.
- [ ] `SKILL.md` frontmatter parses (valid YAML).
- [ ] Cline picks the skill up when prompted with the trigger.

## Extending

> **TODO(customize):** This meta-skill is intentionally generic. The team may want to add house-specific frontmatter fields (e.g., `owner: <team>`, `version: 1.0`) — update the template and any consuming tools.
