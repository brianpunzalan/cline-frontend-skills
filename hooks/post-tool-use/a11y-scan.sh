#!/usr/bin/env bash
# a11y-scan: Quick static a11y scan on a changed component file.
# Event: post-tool-use
# Filter: Edit/Write on *.tsx
#
# Detects high-signal a11y smells. NOT a replacement for axe/runtime checks —
# this is a fast sanity pass that surfaces obvious defects.

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"

if [[ "$TOOL" != "Write" && "$TOOL" != "Edit" ]]; then
  exit 0
fi

case "$FILE" in
  *.tsx|*.jsx) ;;
  *) exit 0 ;;
esac

case "$FILE" in
  *.test.tsx|*.stories.tsx|*/node_modules/*) exit 0 ;;
esac

[[ ! -f "$FILE" ]] && exit 0

WARNINGS=()

# <div onClick=  → likely should be <button>
if grep -nE '<div[^>]*\bonClick\b' "$FILE" >/dev/null 2>&1; then
  while IFS= read -r line; do
    WARNINGS+=("non-semantic interactive div: $line")
  done < <(grep -nE '<div[^>]*\bonClick\b' "$FILE")
fi

# <span onClick=  → likely should be <button>
if grep -nE '<span[^>]*\bonClick\b' "$FILE" >/dev/null 2>&1; then
  while IFS= read -r line; do
    WARNINGS+=("non-semantic interactive span: $line")
  done < <(grep -nE '<span[^>]*\bonClick\b' "$FILE")
fi

# outline: none / outline: 0 without focus-visible nearby
if grep -nE 'outline:\s*(none|0)' "$FILE" >/dev/null 2>&1; then
  if ! grep -qE 'focus-visible' "$FILE"; then
    while IFS= read -r line; do
      WARNINGS+=("outline removed without :focus-visible: $line")
    done < <(grep -nE 'outline:\s*(none|0)' "$FILE")
  fi
fi

# <img without alt
if grep -nE '<img(\s+[^>]*)?>' "$FILE" | grep -vE 'alt=' >/dev/null 2>&1; then
  while IFS= read -r line; do
    WARNINGS+=("<img> without alt: $line")
  done < <(grep -nE '<img(\s+[^>]*)?>' "$FILE" | grep -vE 'alt=')
fi

# IconButton-like patterns without aria-label
if grep -nE '<(Icon|Avatar|IconButton)[^>]*>' "$FILE" >/dev/null 2>&1; then
  while IFS= read -r line; do
    # Skip if aria-label present on the same line
    if [[ ! "$line" =~ aria-label ]] && [[ ! "$line" =~ aria-labelledby ]]; then
      WARNINGS+=("Icon/Avatar without aria-label nearby: $line")
    fi
  done < <(grep -nE '<(Icon|Avatar|IconButton)[^>]*>' "$FILE")
fi

# tabindex > 0
if grep -nE 'tabIndex={[1-9]' "$FILE" >/dev/null 2>&1; then
  while IFS= read -r line; do
    WARNINGS+=("positive tabIndex: $line")
  done < <(grep -nE 'tabIndex={[1-9]' "$FILE")
fi

# autoFocus prop (usually disorienting for screen readers)
if grep -nE '\bautoFocus\b' "$FILE" >/dev/null 2>&1; then
  while IFS= read -r line; do
    WARNINGS+=("autoFocus — usually disorienting; manage focus explicitly: $line")
  done < <(grep -nE '\bautoFocus\b' "$FILE")
fi

if [[ ${#WARNINGS[@]} -gt 0 ]]; then
  echo "[a11y-scan] Warnings for $FILE:"
  for w in "${WARNINGS[@]}"; do
    echo "  ⚠ $w"
  done
  echo ""
  echo "Run /audit-accessibility $FILE for a full audit."
  # Warn but do not block — this is post-tool-use
fi

exit 0
