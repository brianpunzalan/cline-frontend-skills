#!/usr/bin/env bash
# auto-generate-story-stub: When a new component .tsx is created without a stories file, create a stub.
# Event: post-tool-use
# Filter: Write tool on src/components/<Name>/<Name>.tsx

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"

if [[ "$TOOL" != "Write" ]]; then
  exit 0
fi

# Only act on component files (skip stories, tests, types, etc.)
case "$FILE" in
  *.test.tsx|*.stories.tsx|*.types.tsx|*.mdx|*/index.tsx) exit 0 ;;
esac

case "$FILE" in
  */src/components/*/*.tsx|*/src/features/*/*.tsx) ;;
  *) exit 0 ;;
esac

DIR="$(dirname "$FILE")"
NAME="$(basename "$FILE" .tsx)"
STORY_FILE="$DIR/$NAME.stories.tsx"

# Skip if stories file already exists
[[ -f "$STORY_FILE" ]] && exit 0

REPO_ROOT="${CLINE_REPO_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
TEMPLATE="$REPO_ROOT/templates/component.stories.tsx.template"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "[auto-generate-story-stub] Template missing at $TEMPLATE. Skipping."
  exit 0
fi

# Substitute component name into the template
sed -e "s|__COMPONENT_NAME__|$NAME|g" \
    -e "s|__COMPONENT_PATH__|./$NAME|g" \
    "$TEMPLATE" > "$STORY_FILE"

echo "[auto-generate-story-stub] Created stub: $STORY_FILE"
echo "Run /add-story $NAME to flesh out the stories."

exit 0
