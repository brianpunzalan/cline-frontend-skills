#!/usr/bin/env bash
# validate-component-path: Enforce that new components land at src/components/<Name>/<Name>.tsx
# Event: pre-tool-use
# Filter: Write tool creating *.tsx files

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"

# Only act on Write tool — Edit is for existing files
if [[ "$TOOL" != "Write" ]]; then
  exit 0
fi

# Only act on *.tsx files
if [[ "$FILE" != *.tsx ]]; then
  exit 0
fi

# Skip test files, story files, mdx, types
case "$FILE" in
  *.test.tsx|*.stories.tsx|*.types.tsx|*.mdx) exit 0 ;;
esac

# Skip files inside e2e, scripts, build artifacts
case "$FILE" in
  */e2e/*|*/scripts/*|*/dist/*|*/build/*) exit 0 ;;
esac

# Component files must be at src/components/<Name>/<Name>.tsx, src/features/<Feature>/<Name>.tsx,
# src/pages/<Name>/<Name>Page.tsx, or src/app/<route>/<file>.tsx (Next App Router)
case "$FILE" in
  */src/components/*/*.tsx) ;;
  */src/features/*/*.tsx) ;;
  */src/pages/*/*.tsx) ;;
  */src/app/*) ;;
  */src/hooks/*) ;;
  */src/contexts/*) ;;
  *)
    cat <<EOF
[validate-component-path] Component path violates convention:
  $FILE

Allowed patterns:
  src/components/<Name>/<Name>.tsx       — primitive or composite components
  src/features/<feature>/<Name>.tsx      — feature-specific components
  src/pages/<Name>/<Name>Page.tsx        — route-level pages
  src/app/<route>/page.tsx               — Next.js App Router pages
  src/hooks/use<Name>.ts                 — custom hooks
  src/contexts/<Name>Context.tsx         — context providers

See .clinerules/01-react-conventions.md for the full layout.
EOF
    exit 1
    ;;
esac

# Component file name must match its parent directory
BASENAME="$(basename "$FILE" .tsx)"
PARENT="$(basename "$(dirname "$FILE")")"

# Exceptions: index.ts, files inside src/app/, src/pages
case "$FILE" in
  */src/app/*) exit 0 ;;
  *index.tsx) exit 0 ;;
esac

if [[ "$BASENAME" != "$PARENT" && "$BASENAME" != "${PARENT}Page" ]]; then
  cat <<EOF
[validate-component-path] Component file name should match its folder:
  Folder:  $PARENT
  File:    $BASENAME.tsx

Expected: $PARENT/$PARENT.tsx
or for pages: $PARENT/${PARENT}Page.tsx

See .clinerules/01-react-conventions.md
EOF
  exit 1
fi

exit 0
