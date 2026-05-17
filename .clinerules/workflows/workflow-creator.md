# /workflow-creator

Scaffold a new workflow (slash command) in `.clinerules/workflows/`.

A good workflow is opinionated, repeatable, and testable. It encodes a recipe Cline can execute consistently when prompted.

## Inputs

- **Workflow name** (kebab-case, used as the slash command) — `migrate-storybook-6-to-7`.
- **One-line purpose** — "Migrate Storybook 6 stories to CSF3."
- **Trigger conditions** — when should the user invoke this?
- **Inputs** — what does the user provide?
- **Steps** — high-level outline (optional; the creator will help structure).

If any are missing, ask via a single `AskUserQuestion` batch.

## Steps

### 1. Validate the name

- Kebab-case.
- No collision with existing workflows (`ls .clinerules/workflows/`).
- Short enough to type (< 30 chars ideal).

### 2. Confirm the shape

Every workflow file follows this structure:

```markdown
# /<name>

<one-line purpose>

## Inputs
- <input 1>
- <input 2>

## Steps

### 1. <step name>
<concrete instruction>

### 2. <step name>
<concrete instruction>

## Self-review
- [ ] <check>
- [ ] <check>

## Related
- Rule: <links>
- Skill: <links>
- Workflow: <links>
```

### 3. Walk the user through each section

For each section, prompt them to fill it in, then assemble the document.

**Tips Cline should share with the user:**

- **One concrete instruction per step.** Avoid bullets that aggregate multiple actions; split.
- **State what to ask the user.** If the workflow needs clarification, write it: "Ask the user to confirm X."
- **State what to verify before declaring done.** The Self-review checklist is the deliverable bar.
- **Reference rules and other workflows.** Don't restate; link.
- **Edge cases at the bottom.** Capture the "what could go wrong" so future runs handle them.

### 4. Write the file

Location: `.clinerules/workflows/<name>.md`.

After writing, verify:
- The file is readable.
- The first line is the heading `# /<name>` (Cline's CLI relies on this for slash discovery).

### 5. Register (if your team has a registry)

> **TODO(customize):** If the team keeps a `docs/workflows.md` index, append the new workflow.

### 6. Self-review (of the new workflow)

- [ ] Inputs section lists every input.
- [ ] Each step has a single concrete action.
- [ ] Self-review checklist is non-empty.
- [ ] No instruction is vague ("do the right thing").
- [ ] Edge cases captured.
- [ ] Related links populated.

### 7. Test the workflow

Have the user invoke `/<name>` in a test prompt with a representative input. Iterate on the workflow file based on the result.

## Template

A starter template a creator can stamp out:

```markdown
# /<name>

<one-line purpose>.

## Inputs

- **<input>** — <description>.

## Steps

### 1. <step name>

<concrete instruction>.

### 2. <step name>

<concrete instruction>.

### 3. Self-review

Before reporting done:

- [ ] <check>
- [ ] <check>

## Edge cases

- **<situation>** — <how to handle>.

## Related

- Rule: `.clinerules/<NN-name>.md`
- Skill: `skills/<name>/SKILL.md`
- Workflow: `/<other>`
```

## Anti-patterns to warn about

- **Workflow as a generic "help me with X"** — too broad. Split into focused workflows.
- **Workflow that duplicates a rule** — if it's always-on, it belongs in a rule.
- **Workflow with one step** — that's a prompt, not a workflow.
- **Workflow that hard-codes file paths** — make them inputs.
- **Workflow that doesn't say when to stop** — every workflow needs a "done" signal.
