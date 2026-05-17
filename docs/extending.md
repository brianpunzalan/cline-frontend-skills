# Extending the toolkit

This toolkit is a starting point. Every team should fork it, edit it, and grow it. The four extension surfaces — Rules, Workflows, Skills, Hooks — are deliberately composable.

## Quick reference: which surface to pick

```
Need it to always be true?         → Rule       (.clinerules/*.md)
Need a step-by-step procedure?     → Workflow   (.clinerules/workflows/*.md)
Need reusable expertise + assets?  → Skill      (skills/<name>/SKILL.md)
Need to run on every file save?    → Hook       (hooks/<event>/*.sh)
Need a starting file?              → Template   (templates/*.template)
```

## Customization checklist

When you adopt this toolkit, expect to touch:

1. **`.clinerules/00-design-system-overview.md`** — system identity, import paths.
2. **`.clinerules/04-design-tokens.md`** — token names and scale.
3. **`.clinerules/06-styling-conventions.md`** — pick CSS Modules / Tailwind / VE.
4. **`.clinerules/10-i18n-l10n.md`** — pick `i18next` or `react-intl`.
5. **`hooks/pre-tool-use/check-design-token-violations.sh`** — token regex.
6. **`hooks/pre-tool-use/enforce-import-rules.sh`** — your DS package name.
7. **`templates/component.tsx.template`** — your default component shape.
8. **`.cline/config.json`** — turn on the hooks you want.

Search for `TODO(customize)` to find every customization point.

## Adding a new rule

Use the rule-creator workflow:

```
/rule-creator
```

Or manually:

1. Pick a numeric prefix that doesn't collide.
2. Create `.clinerules/NN-name.md`.
3. Follow the structure in `.clinerules/workflows/rule-creator.md`.
4. Test by starting a fresh Cline session and observing whether the rule is applied.

## Adding a new workflow

Use the workflow-creator:

```
/workflow-creator
```

Or manually:

1. `.clinerules/workflows/<name>.md`.
2. First line: `# /<name>` (Cline parses this).
3. Sections: Inputs, Steps, Self-review, Related.
4. Test by invoking `/<name>` in a new conversation.

## Adding a new skill

Use the skill-creator:

```
/skill-creator
```

Or manually:

1. Create `skills/<name>/`.
2. Add `SKILL.md` with YAML frontmatter.
3. Optionally add `templates/`, `examples/`.
4. Register in `skills/README.md` and root `README.md`.

## Adding a new hook

Use the hook-creator:

```
/hook-creator
```

Or manually:

1. Create `hooks/<event>/<name>.sh`.
2. `chmod +x` it.
3. Register in `.cline/config.json`.
4. Test by exercising the lifecycle event.

## Common extension recipes

### "We use Tailwind, not CSS Modules"

1. Edit `.clinerules/06-styling-conventions.md` — pick the Tailwind section and trim the rest.
2. Edit `templates/component.tsx.template` — replace `clsx(styles.root, ...)` with `cn('px-4 py-2 ...')`.
3. Edit `templates/component.module.css.template` — delete it or replace with `@layer components { ... }`.
4. Edit `hooks/pre-tool-use/check-design-token-violations.sh` to allow Tailwind utility classes.

### "Our DS lives at a different package path"

1. Edit `.clinerules/00-design-system-overview.md` — set the package name.
2. Edit `hooks/pre-tool-use/enforce-import-rules.sh` — update the regex.
3. Edit `hooks/user-prompt-submit/inject-design-context.sh` if the package name lookup uses a different field.

### "We need an automatic CHANGELOG entry per component change"

1. Create `hooks/post-tool-use/append-changelog.sh`.
2. Detect when a component file changes; append a stub entry to `CHANGELOG.md`.
3. Register in `.cline/config.json`.

### "We need to remind Cline of our brand voice on every prompt"

1. Edit `hooks/user-prompt-submit/inject-design-context.sh` to inject a one-line reminder.
2. Or add a rule that captures brand voice (more durable).

### "We use Figma's Code Connect"

1. Create `skills/figma-code-connect/SKILL.md` documenting the integration.
2. Edit `.clinerules/workflows/figma-to-component.md` — pull from Code Connect output instead of asking the user.

## Versioning your fork

If your team's toolkit diverges meaningfully from upstream:

- Tag your fork with semver (`v1.0.0` for the initial cut, `v1.1.0` for new skills, `v2.0.0` for breaking template changes).
- Maintain a `CHANGELOG.md` at the root.
- When upstream releases a new version, cherry-pick changes you want.

## Sharing changes back

If your team writes a skill, workflow, rule, or hook that's broadly useful:

- Make sure customization points are marked `TODO(customize)`.
- Open a PR upstream with a clear "Why this is useful" and "How to adopt" section.

## Anti-patterns to avoid

- **One mega-rule.** Split into focused, < 300-line rules.
- **Rules that overlap.** Cline gets confused. Refactor to single ownership.
- **Workflows that re-state rules.** Workflows do, rules constrain. Link, don't duplicate.
- **Hooks that block on every edit for slow checks.** CI handles slow checks; hooks must be fast.
- **Skills with no examples.** A skill without examples is documentation, not capability.

## Reviewing the toolkit periodically

Once a quarter:

1. Walk `.clinerules/` and ask: "Is this rule still true?"
2. Walk `.clinerules/workflows/` and ask: "Have we used this in the last 90 days?" Archive unused workflows.
3. Walk `skills/` and ask: "Are the examples current?" Update.
4. Walk `hooks/` and ask: "Are the regexes still right?" Update.

Treat the toolkit as production code — it bit-rots if you don't maintain it.
