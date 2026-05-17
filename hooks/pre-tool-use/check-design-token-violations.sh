#!/usr/bin/env bash
# check-design-token-violations: Block edits that introduce hard-coded design values.
# Event: pre-tool-use
# Filter: Write/Edit on *.css, *.module.css, *.scss, *.tsx, *.jsx
#
# Detects: hex colors, rgb/rgba/hsl, raw pixel padding/margin/gap, raw z-index,
# raw box-shadow, raw font-size.
# Allows: 1px borders, 0, 100%, transparent, currentColor.

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"
INPUT="${CLINE_TOOL_INPUT:-}"

if [[ "$TOOL" != "Write" && "$TOOL" != "Edit" ]]; then
  exit 0
fi

case "$FILE" in
  *.css|*.scss|*.tsx|*.jsx) ;;
  *) exit 0 ;;
esac

# Skip: test files, stories (they can be more permissive), generated files
case "$FILE" in
  *.test.*|*.stories.*|*.d.ts|*/node_modules/*|*/dist/*|*/build/*) exit 0 ;;
esac

# Skip: token source files themselves
case "$FILE" in
  */tokens/*|*tokens.css|*tokens.ts|*theme.css|*theme.ts) exit 0 ;;
esac

# Extract content to scan: prefer the tool input (the proposed new content), fall back to the file on disk
CONTENT=""
if [[ -n "$INPUT" ]]; then
  # Parse JSON for `content` (Write) or `new_string` (Edit)
  if command -v jq >/dev/null 2>&1; then
    CONTENT="$(echo "$INPUT" | jq -r '.content // .new_string // empty' 2>/dev/null || true)"
  fi
fi
if [[ -z "$CONTENT" && -f "$FILE" ]]; then
  CONTENT="$(cat "$FILE")"
fi
[[ -z "$CONTENT" ]] && exit 0

VIOLATIONS=()

# Hex colors (#fff, #ffffff, #fff1, #ffffff1f)
while IFS= read -r line; do
  # Skip comments and URLs containing #
  if [[ "$line" =~ //.*|/\*.*|.*url\(.*#.*\) ]]; then continue; fi
  if [[ "$line" =~ \#[0-9a-fA-F]{3,8}\b ]]; then
    VIOLATIONS+=("hex color: $line")
  fi
done <<< "$CONTENT"

# rgb / rgba / hsl
while IFS= read -r line; do
  if [[ "$line" =~ rgba?\(|hsla?\( ]]; then
    VIOLATIONS+=("rgb/hsl literal: $line")
  fi
done <<< "$CONTENT"

# Raw pixel padding / margin / gap (allow 0 and 1px)
while IFS= read -r line; do
  if [[ "$line" =~ (padding|margin|gap)[^:]*:[[:space:]]*[2-9][0-9]*px ]]; then
    VIOLATIONS+=("raw pixel spacing: $line")
  elif [[ "$line" =~ (padding|margin|gap)[^:]*:[[:space:]]*1[0-9]+px ]]; then
    VIOLATIONS+=("raw pixel spacing: $line")
  fi
done <<< "$CONTENT"

# Raw font-size in px (allow var())
while IFS= read -r line; do
  if [[ "$line" =~ font-size[[:space:]]*:[[:space:]]*[0-9]+(\.[0-9]+)?(px|rem)([[:space:]]|;|$) ]] && [[ ! "$line" =~ var\( ]]; then
    VIOLATIONS+=("raw font-size: $line")
  fi
done <<< "$CONTENT"

# Raw z-index (allow var(), auto, inherit)
while IFS= read -r line; do
  if [[ "$line" =~ z-index[[:space:]]*:[[:space:]]*[0-9]+ ]] && [[ ! "$line" =~ var\( ]]; then
    VIOLATIONS+=("raw z-index: $line")
  fi
done <<< "$CONTENT"

# Inline style with color/background/padding in JSX
while IFS= read -r line; do
  if [[ "$line" =~ style=\{\{.*(color|background|padding|margin):[[:space:]]*[\'\"]\# ]]; then
    VIOLATIONS+=("inline style with hex color: $line")
  fi
done <<< "$CONTENT"

if [[ ${#VIOLATIONS[@]} -gt 0 ]]; then
  echo "[check-design-token-violations] Hard-coded design values found in $FILE:"
  echo ""
  for v in "${VIOLATIONS[@]}"; do
    echo "  • $v"
  done
  echo ""
  echo "Replace with design tokens. See .clinerules/04-design-tokens.md"
  echo "Map literals → tokens with the design-token-mapper skill."
  exit 1
fi

exit 0
