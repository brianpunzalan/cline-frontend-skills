#!/usr/bin/env bash
# final-design-system-check: At end of turn, summarize design-system compliance over files changed in this conversation.
# Event: stop
#
# Looks at files changed in the last commits (or staged area) and produces a one-screen summary:
#  - Files touched
#  - Token violations remaining
#  - Components without stories / tests
#  - A11y smells remaining
#
# Output is informational — does not block.

set -euo pipefail

REPO_ROOT="${CLINE_REPO_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$REPO_ROOT"

# Collect changed files relative to main (uncommitted + staged + committed-on-branch)
CHANGED=()
if git rev-parse --verify main >/dev/null 2>&1; then
  while IFS= read -r f; do CHANGED+=("$f"); done < <(git diff --name-only main...HEAD -- '*.tsx' '*.ts' '*.css' '*.module.css' 2>/dev/null || true)
fi
while IFS= read -r f; do CHANGED+=("$f"); done < <(git diff --name-only -- '*.tsx' '*.ts' '*.css' '*.module.css' 2>/dev/null || true)
while IFS= read -r f; do CHANGED+=("$f"); done < <(git diff --name-only --cached -- '*.tsx' '*.ts' '*.css' '*.module.css' 2>/dev/null || true)

# Deduplicate
if [[ ${#CHANGED[@]} -eq 0 ]]; then
  exit 0
fi
CHANGED_UNIQ="$(printf '%s\n' "${CHANGED[@]}" | sort -u)"

# Filter out tests / stories / generated
FILES=()
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  case "$f" in
    *.d.ts|*/node_modules/*|*/dist/*|*/build/*) continue ;;
  esac
  [[ -f "$f" ]] && FILES+=("$f")
done <<< "$CHANGED_UNIQ"

[[ ${#FILES[@]} -eq 0 ]] && exit 0

TOKEN_HITS=0
A11Y_HITS=0
COMPONENTS_NO_STORY=()
COMPONENTS_NO_TEST=()

for f in "${FILES[@]}"; do
  # Token hits in CSS/TSX
  case "$f" in
    *.css|*.tsx)
      if grep -qE '#[0-9a-fA-F]{3,8}\b' "$f" 2>/dev/null \
         || grep -qE '\brgba?\(' "$f" 2>/dev/null \
         || grep -qE '(padding|margin|gap)[^:]*:[[:space:]]*[2-9][0-9]*px' "$f" 2>/dev/null; then
        TOKEN_HITS=$((TOKEN_HITS+1))
      fi
      ;;
  esac

  # A11y smells in TSX
  case "$f" in
    *.tsx)
      if grep -qE '<(div|span)[^>]*\bonClick\b' "$f" 2>/dev/null; then
        A11Y_HITS=$((A11Y_HITS+1))
      fi
      ;;
  esac

  # Component files missing stories or tests
  case "$f" in
    */src/components/*/*.tsx|*/src/features/*/*.tsx)
      case "$f" in
        *.test.tsx|*.stories.tsx|*.types.tsx|*/index.tsx) ;;
        *)
          dir="$(dirname "$f")"
          name="$(basename "$f" .tsx)"
          [[ -f "$dir/$name.stories.tsx" ]] || COMPONENTS_NO_STORY+=("$f")
          [[ -f "$dir/$name.test.tsx" ]] || COMPONENTS_NO_TEST+=("$f")
          ;;
      esac
      ;;
  esac
done

# Print summary
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "  Design System compliance summary (${#FILES[@]} file(s) changed)"
echo "═══════════════════════════════════════════════════════════════"

if [[ $TOKEN_HITS -gt 0 ]]; then
  echo "  ⚠  $TOKEN_HITS file(s) with possible token violations"
  echo "     → Run: /audit-design-tokens"
fi

if [[ $A11Y_HITS -gt 0 ]]; then
  echo "  ⚠  $A11Y_HITS file(s) with a11y smells"
  echo "     → Run: /audit-accessibility"
fi

if [[ ${#COMPONENTS_NO_STORY[@]} -gt 0 ]]; then
  echo "  ⚠  ${#COMPONENTS_NO_STORY[@]} component(s) without stories:"
  for c in "${COMPONENTS_NO_STORY[@]}"; do
    echo "       $c"
  done
  echo "     → Run: /add-story <Name>"
fi

if [[ ${#COMPONENTS_NO_TEST[@]} -gt 0 ]]; then
  echo "  ⚠  ${#COMPONENTS_NO_TEST[@]} component(s) without tests:"
  for c in "${COMPONENTS_NO_TEST[@]}"; do
    echo "       $c"
  done
  echo "     → Run: /add-tests <Name>"
fi

if [[ $TOKEN_HITS -eq 0 && $A11Y_HITS -eq 0 && ${#COMPONENTS_NO_STORY[@]} -eq 0 && ${#COMPONENTS_NO_TEST[@]} -eq 0 ]]; then
  echo "  ✓  No obvious compliance issues."
fi

echo "═══════════════════════════════════════════════════════════════"

exit 0
