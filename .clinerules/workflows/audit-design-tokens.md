# /audit-design-tokens

Find and replace hard-coded design values with tokens. Surface findings that need design review.

## Inputs

- **Target** — file path, directory, or glob (`src/**/*.tsx`, `src/components/Card/**`).
- (Optional) **Mode** — `report` (default) or `fix`.

## Steps

### 1. Scan

Run these searches over the target:

| Category | Pattern (regex) |
| --- | --- |
| Hex color | `#[0-9a-fA-F]{3,8}\b` |
| RGB / RGBA | `\brgba?\(` |
| HSL / HSLA | `\bhsla?\(` |
| Named color | `\b(red\|blue\|green\|...)\b` in `color:`/`background` |
| Spacing px | `(padding\|margin\|gap)\s*:\s*\d+px` |
| Spacing rem | `(padding\|margin\|gap)\s*:\s*[\d.]+rem` (verify against token scale) |
| Border radius | `border-radius\s*:\s*\d` |
| Box-shadow | `box-shadow\s*:\s*[^v]` (anything not starting with `var(`) |
| Font size | `font-size\s*:\s*\d` |
| Z-index | `z-index\s*:\s*\d` |
| Animation duration | `\d+ms\|\d+s` in `transition`/`animation` |

Skip:

- `1px` borders (allowed).
- `0`.
- `100%`, `auto`, `min-content`, etc.
- Values inside test files (acceptable for snapshot-style assertions).
- Generated files (`*.css.d.ts`).

### 2. Resolve each finding to a token

For each hit, propose the closest token. Use the token table in `.clinerules/04-design-tokens.md`.

```
Found: #0066ff (src/components/Banner/Banner.module.css:14)
Match: var(--color-action-primary-default)
Confidence: high (exact match)

Found: padding: 14px (src/components/Card/Card.module.css:8)
Match: var(--space-4) [16px] OR var(--space-3) [12px]
Confidence: low (no exact token; closest is 12px or 16px)
Recommendation: Ask design which is intended.
```

### 3. Report

```
# Token Audit: <target>
Files scanned: 47
Findings: 32

## High-confidence replacements (29)
Apply automatically if user agrees:

| File | Line | Found | Token |
| --- | --- | --- | --- |
| Banner.module.css | 14 | #0066ff | var(--color-action-primary-default) |
| Card.module.css | 22 | margin: 16px | var(--space-4) |
| ...                |    |              |                       |

## Needs design review (3)

| File | Line | Found | Notes |
| --- | --- | --- | --- |
| Tooltip.module.css | 5 | #FFFAE6 | No semantic match; closest is --ref-color-yellow-50. Likely a new "warning surface" token. |
| Chart.module.css | 18 | padding: 14px | Off-grid value. Confirm with design — 12 or 16? |
| ...                |    |              |                       |
```

### 4. Apply (only if user opts in)

For each high-confidence finding:

1. Edit the file.
2. Run the file's tests + typecheck.
3. Show diff to the user before moving on (or batch by file).

For low-confidence findings:

- Do not apply.
- Open a list of "items for design review" with file links.

### 5. Verify

After applying:

- Run the relevant Storybook stories and visually scan for unintended changes.
- Run unit + integration tests.
- Run Chromatic (or equivalent) to catch visual regressions.

### 6. Edge cases

- **Brand colors in marketing pages** — sometimes deliberately literal. Confirm with the user.
- **3rd-party component CSS** — out of scope (e.g., `react-day-picker` internals).
- **Test fixtures** — leave alone unless asked.
- **`currentColor`** — usually fine; flag only if it's masking a missing token.

### 7. Self-review

- [ ] No false positives (e.g., `#fragment` in a URL, `#` in a comment).
- [ ] Confidence labels are honest.
- [ ] Visual regression run after applying.

## Related

- Rule: `.clinerules/04-design-tokens.md`
- Skill: `skills/design-token-mapper/SKILL.md`
- Hook: `hooks/pre-tool-use/check-design-token-violations.sh`
