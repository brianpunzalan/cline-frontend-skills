# /rule-creator

Scaffold a new always-on rule in `.clinerules/`.

Rules are the most powerful — and most easily abused — layer. A rule applies to **every** conversation, every tool call. A loose rule slows Cline down or contradicts other rules. A tight rule pays compounding dividends.

## Inputs

- **Rule name** (kebab-case) — `error-handling`, `mobile-breakpoints`.
- **One-line purpose** — "How errors propagate from the API layer to UI."
- **Scope** — entire repo, specific dir, specific file pattern.
- **Authoritative claims** — what must always be true.

Ask for missing items in one batch.

## Steps

### 1. Choose a numeric prefix

Files in `.clinerules/` are loaded in lexical order. The prefix governs precedence (later wins on conflict).

- `00-09` — system identity, hard invariants.
- `10-19` — domain conventions (i18n, state, forms).
- `20-29` — product-specific overrides.
- `90-99` — escape hatches and "do not do this" notes.

Find the next available number in your range.

### 2. Confirm the shape

Standard structure:

```markdown
# <Rule title>

<One-paragraph why this rule exists.>

## <Section 1: a precise, falsifiable statement>

<Details and examples.>

## Forbidden

<List of patterns the rule rules out. Each with an example.>

## Verification

<How Cline should check compliance.>

## Customization

<What teams may want to override per project.>
```

### 3. Be precise

Each claim in a rule must be **falsifiable**. Vague rules are noise.

| ❌ Vague | ✅ Precise |
| --- | --- |
| "Write clean code." | "Function components must not exceed 200 lines. Extract sub-components or hooks when they do." |
| "Use good types." | "All exported components declare their props with TypeScript; `any` is a defect." |
| "Be accessible." | "Every focusable element has an accessible name from one of: visible text, `aria-label`, `aria-labelledby`, associated `<label>`." |
| "Don't hard-code stuff." | "Color, spacing, radius, shadow, type-size, z-index, duration: use `var(--*)` tokens. Hex literals are forbidden." |

### 4. Show examples

Every rule includes at least one **do** and one **don't** example with code.

### 5. Avoid contradicting other rules

Before writing, grep for related rules:

```bash
grep -l "<keyword>" .clinerules/*.md
```

If you find overlap, either:
- Extend the existing rule (preferred).
- Explicitly note the override and link to the rule being amended.

### 6. Mark customization points

Anywhere a team will likely diverge, leave a `TODO(customize)` marker so adopters can find them with grep.

### 7. Write the file

Location: `.clinerules/<NN>-<name>.md`.

After writing, verify:
- Markdown renders.
- No broken internal links.
- No conflicting claims with sibling rules.

### 8. Self-review (of the new rule)

- [ ] Every claim is falsifiable.
- [ ] Every section has a concrete example.
- [ ] Forbidden patterns enumerated with examples.
- [ ] Customization points marked.
- [ ] Doesn't contradict existing rules (or explicitly overrides them).
- [ ] Numeric prefix is correct for the rule's scope.
- [ ] Not duplicating content from another rule — links instead.

### 9. Test

Open a new conversation and observe whether Cline applies the rule. If it doesn't, the rule probably needs:
- More specific triggers ("when generating a form, ...").
- Better examples.
- Or it overlaps with a rule that's overriding it.

## Anti-patterns

- **Rules that say "be a good developer."** Useless. Be specific.
- **Rules longer than 300 lines.** Split into sub-rules.
- **Rules without examples.** Add at least one Do/Don't.
- **Rules that contradict the toolchain.** If `eslint` says one thing and the rule says another, fix one of them.
- **Rules that are project-specific in a shared toolkit.** Mark with `TODO(customize)` or split into a separate file.
- **Rules that re-state TS / eslint rules.** Reference, don't restate; the lint config is the source of truth.

## Template

```markdown
# <Rule title>

> Why this rule exists in one paragraph.

## <Section name>

<Specific, falsifiable claim>.

Example:

```tsx
// ✅
<good />

// ❌
<bad />
```

## Forbidden

- `<pattern>` — <why>.

## Verification

Cline must, before reporting done:

1. <check>
2. <check>

## Customization

> **TODO(customize):** <what teams may want to override>.
```
