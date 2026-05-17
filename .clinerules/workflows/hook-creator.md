# /hook-creator

Scaffold a new lifecycle hook in `hooks/<event>/`.

Hooks are **shell scripts** Cline runs at specific lifecycle events (pre-tool-use, post-tool-use, stop, user-prompt-submit). They are the most reliable way to enforce a constraint — if it's in a hook, it always runs.

## When to make a hook vs a rule

| Need | Use |
| --- | --- |
| Run code on every tool call / save / message | **Hook** |
| Tell Cline how to think about a problem | **Rule** |

Use hooks for mechanical, deterministic checks (lint, format, regex scan, file existence). Use rules for judgment.

## Hook events

| Event | Fires when | Typical use |
| --- | --- | --- |
| `user-prompt-submit` | Before every user prompt is processed | Inject context, prepend reminders |
| `pre-tool-use` | Before a tool call (Edit, Write, Bash) | Validate, gate, redirect |
| `post-tool-use` | After a tool call succeeds | Format, lint, auto-stub |
| `stop` | When Cline finishes a turn | Summary, drift check, compliance roll-up |

## Inputs

- **Hook name** (kebab-case) — `check-no-default-exports`.
- **Event** — which of the four lifecycle events.
- **Trigger filter** — which tool / which file pattern / always.
- **Behavior** — block + message, warn, mutate, inject context.

Ask via `AskUserQuestion` if missing.

## Steps

### 1. Choose the event and filter

```
event: post-tool-use
tool: Edit | Write
match: src/components/**/*.tsx
```

The narrower the filter, the lower the cost.

### 2. Decide the exit behavior

| Exit | Effect |
| --- | --- |
| `exit 0` | Allow, no message |
| `exit 0` with stdout | Allow, message shown to user |
| `exit 1` | Block (for `pre-tool-use`); for `post-tool-use`, message + warning |
| `exit 2` | Block with error message to Cline (for `pre-tool-use`) |

### 3. Write the script

Hooks are shell scripts. Keep them small, fast (< 200ms ideal), and dependency-light.

Template:

```bash
#!/usr/bin/env bash
# <hook-name>: <one-line purpose>
# Event: <event>
# Filter: <filter description>

set -euo pipefail

# Cline passes context via env vars:
#   CLINE_TOOL_NAME       — e.g., "Edit"
#   CLINE_TOOL_INPUT      — JSON of the tool's args
#   CLINE_FILE_PATH       — for file-modifying tools
#   CLINE_REPO_ROOT       — absolute path to repo
#   CLINE_CONVERSATION_ID — current conversation
# (Exact env contract depends on Cline version; check .cline/config.json.)

FILE="${CLINE_FILE_PATH:-}"

# 1. Filter — early exit if not interested
case "$FILE" in
  src/components/*.tsx|src/components/*.css) ;;
  *) exit 0 ;;
esac

# 2. The check
if grep -qE '#[0-9a-fA-F]{3,8}\b' "$FILE"; then
  echo "[<hook-name>] Hard-coded hex color found in $FILE."
  echo "Use a design token (var(--color-*)). See .clinerules/04-design-tokens.md"
  exit 1   # block the tool call
fi

exit 0
```

### 4. Make it executable

```bash
chmod +x hooks/<event>/<name>.sh
```

### 5. Register in `.cline/config.json`

```jsonc
{
  "hooks": {
    "pre-tool-use": [
      {
        "match": { "tool": ["Edit", "Write"] },
        "command": "./hooks/pre-tool-use/<name>.sh"
      }
    ]
  }
}
```

### 6. Test

In a side conversation, attempt the action the hook should block / observe / mutate. Confirm the script's stdout / stderr appears as expected and that exit codes have the right effect.

### 7. Self-review

- [ ] Script is `chmod +x`.
- [ ] First line is `#!/usr/bin/env bash` (or `#!/usr/bin/env zsh` if intentional).
- [ ] `set -euo pipefail`.
- [ ] Fast (< 200ms in the typical case).
- [ ] Outputs a clear, actionable message on failure.
- [ ] Doesn't require network unless deliberately.
- [ ] Doesn't depend on a specific user's PATH (use full paths or `command -v` checks).
- [ ] Registered in `.cline/config.json`.

## Best practices

- **Early exit** on non-matching files. Most hook runs do nothing — make that path cheap.
- **Be informative.** If you block, tell the user how to fix. Reference a rule file.
- **Don't auto-fix without telling the user.** Surprises lose trust.
- **Idempotent.** A hook that mutates should produce the same output on the same input.
- **Quoting.** Always quote `"$FILE"`. Files can contain spaces.
- **Limit scope.** A hook that scans the whole repo on every tool call is too expensive — scan only the changed file.

## Anti-patterns

- **A hook that runs the full test suite on every save.** Too slow. Use CI for that.
- **A hook that calls an LLM.** Now a hook depends on the network and your wallet. Use a rule instead.
- **A hook that mutates without logging.** Files change with no audit trail.
- **A hook that fails silently.** Catastrophic — invisible to the user.

## Examples (already shipped in this toolkit)

- `hooks/pre-tool-use/check-design-token-violations.sh` — block edits that introduce hex colors.
- `hooks/post-tool-use/format-on-save.sh` — run prettier on changed files.
- `hooks/post-tool-use/auto-generate-story-stub.sh` — create a story file when a new component file appears.
- `hooks/stop/final-design-system-check.sh` — print a compliance summary at end of turn.

## Related

- Skill: `skills/skill-creator/SKILL.md` (the parallel concept for skills).
- Workflow: `/workflow-creator`, `/rule-creator`.
