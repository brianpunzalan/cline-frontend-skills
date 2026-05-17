# Hooks

Hooks are **shell scripts** Cline runs at specific lifecycle events. They are the most reliable way to enforce a constraint — if it's in a hook, it always runs.

## Events

| Event | When | Typical use |
| --- | --- | --- |
| `user-prompt-submit` | Before user prompt is processed | Inject context, prepend reminders |
| `pre-tool-use` | Before a tool call | Validate, gate, redirect |
| `post-tool-use` | After a tool call succeeds | Format, lint, auto-stub |
| `stop` | When Cline finishes a turn | Summary, drift check |

## Layout

```
hooks/
├── pre-tool-use/
│   ├── validate-component-path.sh
│   ├── check-design-token-violations.sh
│   └── enforce-import-rules.sh
├── post-tool-use/
│   ├── format-on-save.sh
│   ├── auto-generate-story-stub.sh
│   ├── auto-generate-test-stub.sh
│   ├── a11y-scan.sh
│   └── token-lint.sh
├── stop/
│   └── final-design-system-check.sh
└── user-prompt-submit/
    └── inject-design-context.sh
```

## Activation

Hooks are registered in `.cline/config.json`. Make scripts executable:

```bash
chmod +x hooks/**/*.sh
```

## Environment variables Cline passes

> **TODO(customize):** Exact env var names depend on the Cline version. Check `.cline/config.json` and the installed Cline release notes.

Commonly available:

| Var | Description |
| --- | --- |
| `CLINE_TOOL_NAME` | e.g., `Edit`, `Write`, `Bash` |
| `CLINE_TOOL_INPUT` | JSON of the tool's args |
| `CLINE_FILE_PATH` | Absolute path to a file the tool will modify |
| `CLINE_REPO_ROOT` | Repo absolute path |
| `CLINE_CONVERSATION_ID` | Current conversation |

Hooks should `set -euo pipefail` and exit fast on irrelevant inputs.

## Exit semantics

| Exit | pre-tool-use | post-tool-use | stop | user-prompt-submit |
| --- | --- | --- | --- | --- |
| `0` (silent) | allow | allow | allow | allow |
| `0` with stdout | allow + show output | allow + show output | show output | inject into prompt |
| `1` | block + error to user | warn to user | warn to user | warn to user |
| `2` | block + error to Cline | log | log | log |

## Authoring

Use `/hook-creator` to scaffold a new hook. Highlights:

- Quote `"$FILE"` everywhere.
- Filter early; most invocations should do nothing.
- Be fast (< 200ms in the typical case).
- Output an actionable message on failure.
- Reference a rule file in the failure message so users know where to learn more.

## Disabling

To temporarily disable all hooks: comment out the `hooks` block in `.cline/config.json` or rename it.
To disable one: remove its entry from the registration.
