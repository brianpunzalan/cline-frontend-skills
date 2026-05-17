# Migration: `@yourco/legacy-ui` → `@yourco/ui`

> Example migration plan. Copy this format for your own migrations.

## Scope

Migrate all usages of the deprecated `@yourco/legacy-ui` package to `@yourco/ui` 4.x.

## Stats (pre-migration)

| Symbol | Call sites |
| --- | --- |
| `LegacyButton` | 87 |
| `LegacyCard` | 43 |
| `LegacyInput` | 102 |
| `LegacyModal` | 14 |
| `LegacyTable` | 6 |
| `LegacyTabs` | 22 |

Total: ~274 call sites across 142 files.

## Translation table

### `LegacyButton` → `Button`

| Legacy prop | New prop | Notes |
| --- | --- | --- |
| `isPrimary={true}` | `variant="primary"` | |
| `isPrimary={false}` | `variant="secondary"` | |
| `color="red"` | `variant="danger"` | |
| `color="green"` | `variant="success"` | |
| `loud` | DROP | Replace with `variant="primary"` + `size="lg"`; review each site |
| `size="small"` | `size="sm"` | |
| `size="medium"` | `size="md"` | |
| `size="large"` | `size="lg"` | |
| `onClick` | `onClick` | Unchanged |
| `disabled` | `disabled` | **Behavior change:** now blocks `onClick` (previously fired) |

### `LegacyCard` → `Card`

| Legacy prop | New prop | Notes |
| --- | --- | --- |
| `withShadow` | `elevation="raised"` | |
| `withBorder` | `elevation="flat"` + `bordered` | |
| `header` | `<Card.Header>` slot | Move from prop to children |
| `footer` | `<Card.Footer>` slot | |

### `LegacyInput` → `Field.Input`

| Legacy prop | New prop | Notes |
| --- | --- | --- |
| `label` | `<Field.Label>` | Now a sibling, not a prop |
| `errorMessage` | `<Field.Error>` | Now a sibling |
| `helperText` | `<Field.Hint>` | Now a sibling |

Requires wrapping each instance in `<Field>`.

## Phased plan

### Phase 1 — Imports (low risk)
- Rename `from '@yourco/legacy-ui'` → `from '@yourco/ui'` across the codebase via codemod.
- Run typecheck. Expect failures: types changed.

**Slice owner:** Mechanical. Codemod `codemods/01-rename-imports.ts`.

### Phase 2 — `LegacyButton` (medium risk, 87 sites)
- Rename `isPrimary` → `variant`.
- Rename `color` → `variant` mapping.
- Static-codemod where possible; flag dynamic cases for human review.
- Audit: 4 sites use `loud`. Replace per design's direction.
- Behavior change: `disabled` now blocks `onClick`. Audit 12 sites that might have relied on the old behavior. Update 6 tests.

**Slice owner:** Engineer + design pairing on `loud` sites.

### Phase 3 — `LegacyInput` (medium risk, 102 sites)
- Each `<LegacyInput label="..." errorMessage="..." />` becomes `<Field>` wrapping `<Field.Label>`, `<Field.Input>`, `<Field.Error>`.
- AST codemod possible but template is intricate; expect ~30% manual fixes.

**Slice owner:** Forms / accounts team.

### Phase 4 — Cards, Modals, Tabs, Tables
Smaller volumes, similar patterns. Apply during phase-3 windows.

## Risks

| Risk | Mitigation |
| --- | --- |
| Behavior change on `disabled` Button | Audit 12 sites; update tests. 1 site uses for analytics — replace with `onClickCapture`. |
| `LegacyInput` → `Field` requires restructuring | Codemod handles 70% of cases; 30% manual. Pair-review. |
| Visual regression on Card elevations | Chromatic baselines updated and reviewed. |

## Verification per phase

- `pnpm typecheck` — must pass.
- `pnpm test` — must pass.
- `pnpm chromatic` — visual diffs reviewed and accepted.
- Manual click-through on highest-traffic surfaces (Dashboard, Orders, Account).

## Sign-off

- [ ] Phase 1 — imports renamed
- [ ] Phase 2 — Button migrated
- [ ] Phase 3 — Input migrated
- [ ] Phase 4 — Cards, Modals, Tabs, Tables migrated
- [ ] Final — `@yourco/legacy-ui` removed from `package.json`
- [ ] CHANGELOG entry added
- [ ] Migration archived in `docs/migrations/`
