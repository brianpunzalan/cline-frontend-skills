#!/usr/bin/env bash
# format-on-save: Run prettier and eslint --fix on the changed file.
# Event: post-tool-use
# Filter: Edit/Write on supported file types

set -euo pipefail

TOOL="${CLINE_TOOL_NAME:-}"
FILE="${CLINE_FILE_PATH:-}"

if [[ "$TOOL" != "Write" && "$TOOL" != "Edit" ]]; then
  exit 0
fi

[[ -z "$FILE" || ! -f "$FILE" ]] && exit 0

case "$FILE" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.scss|*.md|*.mdx) ;;
  *) exit 0 ;;
esac

REPO_ROOT="${CLINE_REPO_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"

# Prettier
if [[ -f "$REPO_ROOT/node_modules/.bin/prettier" ]]; then
  if ! "$REPO_ROOT/node_modules/.bin/prettier" --write "$FILE" >/dev/null 2>&1; then
    echo "[format-on-save] prettier failed on $FILE — leaving as is."
  fi
fi

# ESLint (only for JS/TS files)
case "$FILE" in
  *.ts|*.tsx|*.js|*.jsx)
    if [[ -f "$REPO_ROOT/node_modules/.bin/eslint" ]]; then
      if ! "$REPO_ROOT/node_modules/.bin/eslint" --fix "$FILE" >/dev/null 2>&1; then
        echo "[format-on-save] eslint --fix found issues in $FILE — review manually."
      fi
    fi
    ;;
esac

# Stylelint (CSS / SCSS)
case "$FILE" in
  *.css|*.scss)
    if [[ -f "$REPO_ROOT/node_modules/.bin/stylelint" ]]; then
      if ! "$REPO_ROOT/node_modules/.bin/stylelint" --fix "$FILE" >/dev/null 2>&1; then
        echo "[format-on-save] stylelint --fix found issues in $FILE — review manually."
      fi
    fi
    ;;
esac

exit 0
