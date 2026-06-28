#!/usr/bin/env bash
# PostToolUse hook (informational). Runs AFTER a tool call completes. It does NOT
# block anything — PostToolUse can't undo what already happened. Its job is to
# catch the silent reliability failure: a TODO.md that claims done-ness it can't
# back up. It surfaces warnings so Yoda/you SEE drift instead of trusting it.
#
# Wire as a PostToolUse hook matching Edit|Write (fires after files change).
# Output on stdout is shown as context; we keep it quiet unless something's off.

set -uo pipefail

todo="./.council/TODO.md"
[ -f "$todo" ] || exit 0   # no plan in play, nothing to check

warn() { echo "TODO-CHECK: $1"; }

issues=0

# 1. Every plan step should name a verify command. A step with a checked box but
#    no 'verify:' is an unverifiable claim of done-ness.
while IFS= read -r line; do
  case "$line" in
    *'- [x]'*|*'- [X]'*)
      case "$line" in
        *verify:*|*confirmed*by:*) : ;;   # has a verification anchor
        *) warn "checked step has no verify/confirmation: ${line#*] }"; issues=$((issues+1)) ;;
      esac ;;
  esac
done < "$todo"

# 2. If a Definition-of-Done section exists, flag unchecked criteria as NOT done
#    (so a premature 'shipped-ready' can't slip past).
if grep -qiE 'definition of done|acceptance criteria' "$todo"; then
  open_dod="$(grep -cE '^\s*- \[ \]' "$todo" || true)"
  [ "${open_dod:-0}" -gt 0 ] && { warn "$open_dod unchecked done/criteria box(es) remain — not shippable yet"; issues=$((issues+1)); }
fi

# 3. Findings section with open items.
if grep -qi 'findings to resolve' "$todo"; then
  # count unchecked boxes that appear after the findings header
  open_find="$(awk '/[Ff]indings to resolve/{f=1} f && /^\s*- \[ \]/{c++} END{print c+0}' "$todo")"
  [ "${open_find:-0}" -gt 0 ] && { warn "$open_find unresolved finding(s) still open"; issues=$((issues+1)); }
fi

[ "$issues" -eq 0 ] && exit 0
echo "TODO-CHECK: $issues consistency warning(s) above — verify before declaring done."
exit 0   # informational only; never blocks
