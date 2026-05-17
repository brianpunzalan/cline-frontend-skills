#!/usr/bin/env bash
# auto-generate-test-stub: When a new component .tsx is created without a test file, create a stub.
# Event: post-tool-use
# Filter: Write tool on src/components/<Name>/<Name>.tsx

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"

if [[ "$TOOL" != "Write" ]]; then
  exit 0
fi

case "$FILE" in
  *.test.tsx|*.stories.tsx|*.types.tsx|*.mdx|*/index.tsx) exit 0 ;;
esac

case "$FILE" in
  */src/components/*/*.tsx|*/src/features/*/*.tsx) ;;
  *) exit 0 ;;
esac

DIR="$(dirname "$FILE")"
NAME="$(basename "$FILE" .tsx)"
TEST_FILE="$DIR/$NAME.test.tsx"

[[ -f "$TEST_FILE" ]] && exit 0

REPO_ROOT="${CLINE_REPO_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
TEMPLATE="$REPO_ROOT/templates/component.test.tsx.template"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "[auto-generate-test-stub] Template missing at $TEMPLATE. Skipping."
  exit 0
fi

sed -e "s|__COMPONENT_NAME__|$NAME|g" \
    -e "s|__COMPONENT_PATH__|./$NAME|g" \
    "$TEMPLATE" > "$TEST_FILE"

echo "[auto-generate-test-stub] Created stub: $TEST_FILE"
echo "Run /add-tests $NAME to flesh out the tests."

exit 0
