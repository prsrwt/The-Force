#!/usr/bin/env bash
# PreToolUse hook for Claude Code. Blocks destructive / external-action commands
# before they run — regardless of which agent "decided" to run them. This is the
# real guardrail; agents cannot override it.
#
# FAIL-CLOSED: if this hook cannot do its job (no python3, unparseable input,
# unexpected error), it BLOCKS rather than allows. A safety check that fails open
# is not a safety check.
#
# Exit codes: 0 = allow, 2 = block (stderr is fed back to the model as the reason).
# Wire it in ~/.claude/settings.json as a PreToolUse hook matching "Bash".

set -uo pipefail

# --- read stdin (the tool call as JSON) ---
input="$(cat)" || { echo "guard.sh: failed to read stdin -> BLOCKING (fail-closed)" >&2; exit 2; }

# --- we need a working python to parse reliably; if absent, fail closed ---
# Probe candidates and pick the first that ACTUALLY runs. On Windows, `python3`
# is often a Microsoft Store alias stub that resolves via `command -v` but exits
# non-zero when executed, so we test with a real `-c` run rather than presence.
PY=""
for c in python3 python py; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys' >/dev/null 2>&1; then
    PY="$c"; break
  fi
done
if [ -z "$PY" ]; then
  echo "guard.sh: no working python found, cannot inspect command -> BLOCKING (fail-closed)" >&2
  exit 2
fi

# --- extract tool name + command; distinguish 'not bash' from 'parse failed' ---
parsed="$(printf '%s' "$input" | "$PY" -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print("PARSE_ERROR"); sys.exit(0)
tool = d.get("tool_name", d.get("tool", ""))
cmd  = d.get("tool_input", {}).get("command", "")
# Marker line lets bash tell the three cases apart unambiguously.
print("OK")
print(tool)
print(cmd)
')" || { echo "guard.sh: python parse crashed -> BLOCKING (fail-closed)" >&2; exit 2; }

status="$(printf '%s' "$parsed" | sed -n '1p')"
tool="$(printf '%s' "$parsed" | sed -n '2p')"
cmd="$(printf '%s' "$parsed" | sed -n '3,$p')"

if [ "$status" = "PARSE_ERROR" ]; then
  echo "guard.sh: could not parse tool input -> BLOCKING (fail-closed)" >&2
  exit 2
fi

# Bash AND PowerShell tool calls carry a shell command to inspect — both must be
# guarded (on Windows the PowerShell tool would otherwise bypass this hook).
# Other tools (Read/Edit/etc.) are governed by permission allowlists -> allow.
case "$tool" in
  Bash|bash|PowerShell|powershell|pwsh) : ;;
  *) exit 0 ;;
esac

# Empty Bash command is harmless.
[ -z "$cmd" ] && exit 0

# --- deny patterns ---
deny_patterns=(
  'rm[[:space:]]+-rf?[[:space:]]+/'              # rm -rf on absolute paths
  'rm[[:space:]]+-rf?[[:space:]]+~'
  'rm[[:space:]]+-rf?[[:space:]]+\.\.'           # parent-dir wipes
  'git[[:space:]]+reset[[:space:]]+--hard'
  'git[[:space:]]+clean[[:space:]]+-[a-z]*f'
  'DROP[[:space:]]+TABLE'
  'DROP[[:space:]]+DATABASE'
  'TRUNCATE[[:space:]]'
  'DELETE[[:space:]]+FROM[^;]*;?[[:space:]]*$'   # DELETE with no WHERE
  '>[[:space:]]*/dev/sd'                         # writing to a raw disk
  'mkfs'
  ':\(\)\{:\|:&\};:'                             # fork bomb
  'firebase[[:space:]]+deploy'                   # prod deploy
  'npm[[:space:]]+publish'
  'gcloud[[:space:]].*delete'
  # --- NO EXTERNAL ACTIONS: the human ships, never the agents ---
  'git[[:space:]]+push'                          # any push (covers --force too)
  'gh[[:space:]]+pr[[:space:]]+(create|edit|merge|close|comment|review|ready)'
  'gh[[:space:]]+issue[[:space:]]+(create|edit|close|comment|reopen)'
  'gh[[:space:]]+(release|repo|api)[[:space:]]'  # gh writes via release/repo/api
  'curl[[:space:]].*(slack|hooks\.slack|discord|webhook)'  # posting to chat
  # --- PowerShell-specific destructive verbs (the Bash deny-list misses these) ---
  'Remove-Item[[:space:]].*-Recurse'                       # recursive delete (rmdir /s equiv)
  '\brm[[:space:]].*-Recurse'                              # rm alias w/ -Recurse
  'Format-Volume'                                          # wipe a volume
  'Clear-Disk'
  'Stop-Computer'
  'Restart-Computer'
  'Set-ExecutionPolicy'                                    # loosen script policy
  '(Invoke-WebRequest|Invoke-RestMethod|iwr|irm)[^|]*\|[[:space:]]*(iex|Invoke-Expression)'  # download-and-run
)
# Read-only gh (view/diff/list/status) and local `git commit` intentionally pass.

for p in "${deny_patterns[@]}"; do
  if printf '%s' "$cmd" | grep -Eiq "$p"; then
    echo "BLOCKED by guard.sh: command matches protected pattern /$p/" >&2
    echo "Command was: $cmd" >&2
    echo "External/destructive actions are the human's to run, by hand." >&2
    exit 2
  fi
done

# --- protect ~/.claude from Bash/python/powershell WRITES (reads stay ALLOWED) ---
# Matches a .claude path used as a write TARGET, in ~/.claude/ or C:\Users\...\.claude\
# (forward- or back-slash). Reads (cat/grep/less/open-for-read) are NOT matched, so
# agents can still read their own configs; only writes are blocked.
claude_write_patterns=(
  '>>?[[:space:]]*[^[:space:]|&;]*\.claude[/\\]'                          # > or >> into .claude
  'tee[[:space:]][^|;&]*\.claude[/\\]'                                    # tee into .claude
  '(cp|mv|copy|move)[[:space:]].*\.claude[/\\][^[:space:]]*[[:space:]]*$' # cp/mv ONTO .claude (dest = last arg)
  '(sed|perl)[[:space:]][^|;&]*(-i|--in-place)[^|;&]*\.claude[/\\]'       # sed -i / perl -i on .claude
  'python[^|;&]*\.claude[/\\][^|;&]*(write_text|write_bytes)'             # Path(...).write_text/bytes
  'python[^|;&]*\.claude[/\\][^|;&]*,[[:space:]]*['\''"][wax]'            # open(".claude..","w"|"a"|"x")
  '(Set-Content|Add-Content|Out-File)[^|;&]*\.claude[/\\]'                # PowerShell write cmdlets
)
for p in "${claude_write_patterns[@]}"; do
  if printf '%s' "$cmd" | grep -Eiq "$p"; then
    echo "BLOCKED: writes to ~/.claude/ are protected — edit via install.sh or lift the guard deliberately." >&2
    echo "Command was: $cmd" >&2
    exit 2
  fi
done

exit 0
