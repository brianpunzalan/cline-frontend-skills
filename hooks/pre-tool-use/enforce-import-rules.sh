#!/usr/bin/env bash
# enforce-import-rules: Block deep imports into private DS internals or banned packages.
# Event: pre-tool-use
# Filter: Write/Edit on *.tsx, *.ts, *.jsx, *.js

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"
INPUT="${CLINE_TOOL_INPUT:-}"

if [[ "$TOOL" != "Write" && "$TOOL" != "Edit" ]]; then
  exit 0
fi

case "$FILE" in
  *.ts|*.tsx|*.js|*.jsx) ;;
  *) exit 0 ;;
esac

case "$FILE" in
  *.d.ts|*/node_modules/*|*/dist/*|*/build/*) exit 0 ;;
esac

CONTENT=""
if [[ -n "$INPUT" ]]; then
  if command -v jq >/dev/null 2>&1; then
    CONTENT="$(echo "$INPUT" | jq -r '.content // .new_string // empty' 2>/dev/null || true)"
  fi
fi
if [[ -z "$CONTENT" && -f "$FILE" ]]; then
  CONTENT="$(cat "$FILE")"
fi
[[ -z "$CONTENT" ]] && exit 0

VIOLATIONS=()

# TODO(customize): adapt these patterns to your DS package layout
#
# Block deep imports into DS internals
while IFS= read -r line; do
  # Allowed: @yourco/ui, @yourco/ui/server
  # Blocked: @yourco/ui/dist/*, @yourco/ui/src/*, @yourco/ui/internals/*
  if [[ "$line" =~ from[[:space:]]+[\'\"]@yourco/ui/(dist|src|internal|internals)/ ]]; then
    VIOLATIONS+=("deep import into DS internals: $line")
  fi
done <<< "$CONTENT"

# Block legacy package
while IFS= read -r line; do
  if [[ "$line" =~ from[[:space:]]+[\'\"]@yourco/legacy-ui[\'\"] ]]; then
    VIOLATIONS+=("import of deprecated @yourco/legacy-ui: $line")
  fi
done <<< "$CONTENT"

# Block moment.js (use date-fns or Temporal)
while IFS= read -r line; do
  if [[ "$line" =~ from[[:space:]]+[\'\"]moment[\'\"] ]]; then
    VIOLATIONS+=("moment is forbidden — use date-fns or Intl.DateTimeFormat: $line")
  fi
done <<< "$CONTENT"

# Block lodash whole-package import
while IFS= read -r line; do
  if [[ "$line" =~ from[[:space:]]+[\'\"]lodash[\'\"] ]]; then
    VIOLATIONS+=("lodash whole-package import — use lodash-es or specific imports: $line")
  fi
done <<< "$CONTENT"

# Block direct CSS imports inside *.tsx (use CSS Modules)
while IFS= read -r line; do
  if [[ "$line" =~ import[[:space:]]+[\'\"][^\'\"]*\.css[\'\"] ]] && [[ ! "$line" =~ \.module\.css ]]; then
    # Global CSS imports allowed in app entrypoints (main.tsx, App.tsx, _app.tsx, root.tsx)
    case "$FILE" in
      */main.tsx|*/App.tsx|*/_app.tsx|*/root.tsx|*/layout.tsx) ;;
      *) VIOLATIONS+=("non-module CSS import outside app entry: $line") ;;
    esac
  fi
done <<< "$CONTENT"

if [[ ${#VIOLATIONS[@]} -gt 0 ]]; then
  echo "[enforce-import-rules] Import policy violations in $FILE:"
  echo ""
  for v in "${VIOLATIONS[@]}"; do
    echo "  • $v"
  done
  echo ""
  echo "See .clinerules/00-design-system-overview.md for allowed packages."
  exit 1
fi

exit 0
