#!/usr/bin/env bash
# inject-design-context: Inject a one-line reminder of the active design system before the user prompt is processed.
# Event: user-prompt-submit
# Filter: always
#
# Output on stdout is prepended to the user prompt as context.

set -euo pipefail

REPO_ROOT="${CLINE_REPO_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"

# Read the system identity from rule 00 if present
RULE="$REPO_ROOT/.clinerules/00-design-system-overview.md"

if [[ ! -f "$RULE" ]]; then
  exit 0
fi

# Extract the design system name from the rule (line starting with "| Design system name")
NAME="$(grep -E '^\|\s*Design system name' "$RULE" 2>/dev/null | head -n1 | sed -E 's/.*\|\s*(`[^`]+`).*/\1/' | tr -d '`<>' || true)"
PKG="$(grep -E '^\|\s*Org-internal name' "$RULE" 2>/dev/null | head -n1 | sed -E 's/.*\|\s*(`[^`]+`).*/\1/' | tr -d '`<>' || true)"

# Only emit if we have at least one value
if [[ -n "$NAME" || -n "$PKG" ]]; then
  echo "<design-system-context>"
  [[ -n "$NAME" ]] && echo "Active design system: $NAME"
  [[ -n "$PKG"  ]] && echo "Import path: $PKG"
  echo "Apply rules in .clinerules/ when generating UI. Prefer DS primitives, design tokens, and accessible markup."
  echo "</design-system-context>"
fi

exit 0
