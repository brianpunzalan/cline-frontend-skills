#!/usr/bin/env bash
# token-lint: Run stylelint with token rules on changed CSS files.
# Event: post-tool-use
# Filter: Edit/Write on *.css

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"

if [[ "$TOOL" != "Write" && "$TOOL" != "Edit" ]]; then
  exit 0
fi

case "$FILE" in
  *.css|*.scss) ;;
  *) exit 0 ;;
esac

case "$FILE" in
  */node_modules/*|*/dist/*|*/build/*) exit 0 ;;
esac

[[ ! -f "$FILE" ]] && exit 0

REPO_ROOT="${CLINE_REPO_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"

if [[ ! -f "$REPO_ROOT/node_modules/.bin/stylelint" ]]; then
  exit 0
fi

# Run with the project's stylelint config — assume token rules are configured there.
OUTPUT="$(
  "$REPO_ROOT/node_modules/.bin/stylelint" "$FILE" 2>&1 || true
)"

if [[ -n "$OUTPUT" ]]; then
  echo "[token-lint] stylelint findings for $FILE:"
  echo "$OUTPUT"
  echo ""
  echo "See .clinerules/04-design-tokens.md for token rules."
fi

exit 0
