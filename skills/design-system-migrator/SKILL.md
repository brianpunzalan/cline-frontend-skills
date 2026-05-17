---
name: design-system-migrator
description: Bulk-migrate legacy components and call sites to the design system. Handles patterns: prop renames, import paths, token replacements, semantic swaps.
when-to-use:
  - Migrating off a legacy library, a previous DS version, or hand-rolled components.
  - The /migrate-component workflow is running across many files.
when-not-to-use:
  - One-off cosmetic fixes — use /refactor-component.
related:
  rules: [04-design-tokens, 05-component-patterns]
  workflows: [migrate-component, audit-design-tokens]
  skills: [component-creator, design-token-mapper]
---

# Design System Migrator

## Overview

Performs **mechanical and semi-mechanical migrations** at scale. The skill produces a *migration plan*, then executes it in safe slices, with verification between.

Migrations always preserve behavior unless the user explicitly authorizes a behavior change.

## Inputs

- **Source surface** — what's being migrated *from*: package name, import path, regex, file pattern.
- **Target surface** — what's being migrated *to*: DS package, primitive name.
- **Mapping** — old prop → new prop, old variant → new variant.
- **Scope** — which files (default: all that import the source).

## Outputs

- A `MIGRATION.md` plan checked into the branch.
- Per-file diffs.
- A summary report.

## Runbook

### Step 1. Inventory

```bash
# Find every import site
grep -rn "from '@yourco/legacy-ui'" src/

# Per-symbol usage
grep -rn "<LegacyButton" src/
grep -rn "<LegacyCard" src/
```

Produce a table:

| Symbol | Call sites | Patterns of use |
| --- | --- | --- |
| `LegacyButton` | 87 | mostly `primary`/`secondary`; 4 uses of `loud` |
| `LegacyCard` | 43 | 12 with `withShadow`, 31 without |
| ... | | |

### Step 2. Build the mapping

For each symbol, define a translation table. Include behavioral notes.

```
LegacyButton → Button
  Props:
    isPrimary={true}        → variant="primary"
    isPrimary={false}       → variant="secondary"
    color="red"             → variant="danger"
    loud (deprecated)       → DROP (use variant="primary" + size="lg")
    size="small"            → size="sm"
    onClick (unchanged)     → onClick
  Behavior changes:
    - disabled now blocks onClick (was: still fired)
    - loud variant has no equivalent (decision: replace with primary + lg)
  Imports:
    from '@yourco/legacy-ui' → from '@yourco/ui'
```

### Step 3. Plan slices

Order slices by:

1. **Lowest semantic risk first.** Imports, then prop renames, then variant maps, then behavior changes.
2. **Smallest blast radius first.** One file, then directory, then whole app.

Sample slice plan:

```
Slice 1: Update imports (87 files). No behavior change.
Slice 2: Rename props isPrimary, isSecondary → variant. Verify no callers use the booleans dynamically.
Slice 3: Map color="red" → variant="danger". Visual diff in Storybook.
Slice 4: Handle loud variant. Each call site reviewed manually.
Slice 5: Behavior change (disabled blocks onClick). Audit downstream tests for assumptions.
```

### Step 4. Execute Slice 1 — imports

Use a codemod if available (`jscodeshift`, `ts-morph`); otherwise sed for simple cases:

```bash
find src -name '*.tsx' -exec sed -i "s|from '@yourco/legacy-ui'|from '@yourco/ui'|g" {} +
```

Or with a codemod:

```ts
// codemods/rename-import.ts
import { Project } from 'ts-morph';
const project = new Project({ tsConfigFilePath: 'tsconfig.json' });
project.getSourceFiles('src/**/*.tsx').forEach(f => {
  f.getImportDeclarations()
    .filter(d => d.getModuleSpecifierValue() === '@yourco/legacy-ui')
    .forEach(d => d.setModuleSpecifier('@yourco/ui'));
});
project.saveSync();
```

After applying:

- `pnpm typecheck`.
- `pnpm test`.
- Commit "chore: migrate imports @yourco/legacy-ui → @yourco/ui".

### Step 5. Execute Slice 2 — prop renames

For each call site, transform:

```tsx
// Before
<Button isPrimary onClick={...}>Save</Button>
<Button isPrimary={isOwner} onClick={...}>Save</Button>

// After
<Button variant="primary" onClick={...}>Save</Button>
<Button variant={isOwner ? 'primary' : 'secondary'} onClick={...}>Save</Button>
```

Static cases — codemod safely. Dynamic cases — flag for human review.

### Step 6. Handle the long tail

Some sites won't fit the codemod. Build a list:

```
src/admin/Dashboard.tsx:142 — uses `loud` variant
src/legacy/Onboarding.tsx:88 — composed dynamically from a Record
src/features/Settings/SettingsForm.tsx:55 — wrapped in a HOC
```

For each:

- Read context.
- Decide: simple translation, refactor, or escalate.
- Apply.

### Step 7. Verify per slice

After each slice:

- `pnpm typecheck`.
- `pnpm test`.
- Visual diff via Storybook + Chromatic.
- Manual click-through on the most-trafficked surfaces.

### Step 8. Cleanup

- Remove `@yourco/legacy-ui` from `package.json`.
- Remove unused codemods (or keep in a `codemods/` directory for documentation).
- Update `CHANGELOG.md` with breaking changes.
- Update `MIGRATION.md` with what was migrated and any deferred items.

### Step 9. Deprecation shim (optional)

If migrating in waves and call sites can't be all updated at once:

```tsx
// @yourco/legacy-ui/index.ts
export function LegacyButton({ isPrimary, ...rest }: LegacyButtonProps) {
  console.warn('LegacyButton is deprecated. Use <Button> from @yourco/ui.');
  return <Button variant={isPrimary ? 'primary' : 'secondary'} {...rest} />;
}
```

Set a sunset date and tracker.

### Step 10. Report

```
# Migration: @yourco/legacy-ui → @yourco/ui

## Stats
- Files touched: 142
- Call sites updated: 287
- Codemod runs: 4
- Manual fixes: 23
- Tests run: 1,440 (all pass)
- Visual regressions: 3 (reviewed and accepted)

## Behavior changes
1. LegacyButton.disabled now blocks onClick. 4 tests updated.
2. LegacyCard.withShadow → use variant="elevated" (matches "withShadow" 1:1).
3. LegacyTextField.error now requires aria-describedby (no behavior change for users; tests updated).

## Deferred
- src/admin/LegacyTable — too coupled; needs its own migration sprint.
- src/onboarding — uses the dropped "loud" variant; needs design input.

## Bundle delta
- Initial bundle: -34 KB (legacy package fully removed)
```

## Codemod toolkit

Recommended for AST-aware migrations:

- `ts-morph` — high-level TS/TSX manipulation.
- `jscodeshift` (Meta's tool).
- `@codemod/cli` — runs community codemods.

Each migration's codemods live in `codemods/<migration-name>/` for reproducibility.

## Anti-patterns

- **Migrating with regex when AST is required.** Regex on JSX is error-prone for anything dynamic.
- **Migrating everything at once.** Slices reduce risk.
- **Skipping the verification step.** Each slice gets typecheck + tests + visual diff.
- **Removing the legacy package before all sites are migrated.** Build will break.

## Templates

- `templates/migration-plan.md.template`
- `templates/codemod.ts.template`

## Examples

- `examples/imports-codemod.ts`
- `examples/prop-rename-codemod.ts`
- `examples/MIGRATION.md`

## Verification

- [ ] Plan reviewed and approved before execution.
- [ ] Each slice typecheck + tests + visual diff passes.
- [ ] Behavior changes documented in PR.
- [ ] No dangling imports.
- [ ] `CHANGELOG.md` updated.

## Extending

> **TODO(customize):** Add codemod templates for your team's most common patterns (HOC unwrap, style-prop migration, etc.).
