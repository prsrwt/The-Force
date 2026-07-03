#!/usr/bin/env bash
# Installs The Force into ~/.claude/ (Claude Code's global config directory).
# Copies agents/commands/hooks/rules/templates and merges settings.snippet.json's
# hooks + permissions into your existing ~/.claude/settings.json without
# clobbering unrelated settings (theme, model, etc).

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_HOME="${CLAUDE_HOME_OVERRIDE:-$HOME/.claude}"

echo "Installing The Force from $SRC into $CLAUDE_HOME"

mkdir -p "$CLAUDE_HOME"/{agents,commands,hooks,rules,templates}

cp -v "$SRC"/agents/*.md     "$CLAUDE_HOME/agents/"
cp -v "$SRC"/commands/*.md   "$CLAUDE_HOME/commands/"
cp -v "$SRC"/hooks/*         "$CLAUDE_HOME/hooks/"
cp -v "$SRC"/rules/*.md      "$CLAUDE_HOME/rules/"
cp -v "$SRC"/templates/*.md  "$CLAUDE_HOME/templates/"

chmod +x "$CLAUDE_HOME/hooks/guard.sh" "$CLAUDE_HOME/hooks/verify-todo.sh" 2>/dev/null || true

# --- find a working python (guard.sh needs one at runtime too) ---
PY=""
for c in python3 python py; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys' >/dev/null 2>&1; then
    PY="$c"; break
  fi
done
if [ -z "$PY" ]; then
  echo "No working python found — cannot merge settings.json automatically."
  echo "Merge settings.snippet.json into $CLAUDE_HOME/settings.json by hand, then re-run."
  exit 1
fi

# Resolve the {{CLAUDE_HOME}} placeholder to a real path notify.ps1 can use
# (Windows only — the powershell -File hook needs an absolute path; tilde
# expansion isn't reliable across every shell Claude Code might invoke it from).
CLAUDE_HOME_WIN="$CLAUDE_HOME"
if command -v cygpath >/dev/null 2>&1; then
  CLAUDE_HOME_WIN="$(cygpath -m "$CLAUDE_HOME")"
fi

SNIPPET="$SRC/settings.snippet.json"
SETTINGS="$CLAUDE_HOME/settings.json"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"

"$PY" - "$SNIPPET" "$SETTINGS" "$CLAUDE_HOME_WIN" <<'PYEOF'
import json, sys

snippet_path, settings_path, claude_home_win = sys.argv[1:4]

with open(snippet_path, encoding="utf-8") as f:
    snippet = json.load(f)
with open(settings_path, encoding="utf-8") as f:
    settings = json.load(f)

def sub_placeholder(obj):
    if isinstance(obj, str):
        return obj.replace("{{CLAUDE_HOME}}", claude_home_win)
    if isinstance(obj, list):
        return [sub_placeholder(x) for x in obj]
    if isinstance(obj, dict):
        return {k: sub_placeholder(v) for k, v in obj.items()}
    return obj

snippet = sub_placeholder(snippet)

# Merge hooks: concatenate each event's hook list, skip exact duplicates.
settings.setdefault("hooks", {})
for event, entries in snippet.get("hooks", {}).items():
    existing = settings["hooks"].setdefault(event, [])
    for entry in entries:
        if entry not in existing:
            existing.append(entry)

# Merge permissions: union allow/deny lists, preserve order, no duplicates.
settings.setdefault("permissions", {"allow": [], "deny": []})
for key in ("allow", "deny"):
    existing = settings["permissions"].setdefault(key, [])
    for rule in snippet.get("permissions", {}).get(key, []):
        if rule not in existing:
            existing.append(rule)

with open(settings_path, "w", encoding="utf-8") as f:
    json.dump(settings, f, indent=2)
    f.write("\n")

print(f"Merged hooks + permissions into {settings_path}")
PYEOF

echo ""
echo "Done. Restart Claude Code (or run /doctor) to pick up the new agents/commands."
echo "If you're not on Windows, edit the Notification/Stop hooks in $CLAUDE_HOME/settings.json"
echo "to call your platform's own notifier instead of notify.ps1 (e.g. terminal-notifier, notify-send)."
