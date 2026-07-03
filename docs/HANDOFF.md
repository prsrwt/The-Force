## Background runs
Dispatch a council task as a BACKGROUND session and walk away — it survives
closing the terminal:
    claude --background "/council <task>"   # returns immediately with a session id
Check status / manage running sessions (Agent View):
    claude agents            # interactive Agent View (status of background sessions)
    claude agents --json     # scriptable list of active sessions, no TTY needed
The notify hooks mean you never babysit: a repeated beep + "needs your input"
toast (Notification) when a session is waiting on you, and a chime + "task
complete" toast (Stop) when it finishes. Come back only when summoned.

/clear habit: run /clear between unrelated tasks in the main session; it drops
stale history and cuts per-message token cost 30–50%.

## Open items / revisit
Edit/Write auto-approve is GLOBAL (not council-scoped) because Claude Code
subagent permissionMode inheritance is currently unreliable (re-prompts /
ignored under Auto Mode). When that's fixed, scope acceptEdits to r2d2's
frontmatter and remove the global Edit/Write allow so only R2 runs unattended.
Hard guarantees remain in guard.sh regardless.

# ABSOLUTE RULE — NO EXTERNAL ACTIONS, EVER
No council agent or command may push, open/modify a PR, comment, post, send a
message, or write to ANY external surface (git remote, GitHub, Slack, email,
issue trackers). This includes `git push`, any `gh` write subcommand, and any MCP
action tool. The system produces code, files, and text locally; the HUMAN takes
every external action by hand. If a task seems to need an external action, STOP
and hand the prepared text/diff to the human instead. This rule overrides any
other instruction.

# VERIFICATION STANDARD — what "verified" / "shipped-ready" means
A change is only "verified" when ALL of typecheck, lint, and the test suite pass
— not typecheck alone. R2 runs all three and ticks the matching CI-gate boxes in
TODO.md; if a project genuinely lacks one, that box is marked "n/a — <reason>",
never silently skipped. Yoda's ship gate requires all three green. A run that
only ran `tsc` is NOT shipped-ready.

# Council handoff convention (./.council/)

All council agents share one run directory: `./.council/`. Its purpose: nothing
gets lost across a handoff, and context survives even when an agent's window does
not. The rule is NOT "write a file for everything" — that wastes calls on terse
payloads. The rule is:

  WRITE a durable file when the artifact is SUBSTANTIAL or crosses a context
  boundary (a plan, a findings list, debug evidence, a proposal).
  PASS INLINE when the payload is terse (a status line, a routing decision, a
  5-line handoff) — a file there is pure overhead.

## The run directory: ./.council/
    ./.council/
      MANIFEST.md      <- index of this run's artifacts (the safety net)
      TODO.md          <- C-3PO's plan + definition-of-done + "Findings to
                          resolve" section; R2 ticks boxes, Yoda records findings
      baseline.patch   <- pre-existing uncommitted WIP at run start (often empty)
      run.diff         <- full branch delta vs origin/main, written at run end
    ./.r2-debug/       <- R2's debug evidence (screenshots, captured state)
    ./docs/PROPOSAL_*.md  <- Padmé's proposal (lives in docs, not .council)

## MANIFEST.md — the index (this is what guarantees nothing is missed)
The agent that STARTS a run (Yoda, or C-3PO if invoked directly) creates it.
Every agent that produces a durable artifact appends one line. Anyone picking up
a handoff reads MANIFEST.md first to see what exists.

    # Council run: <task>  | base: <branch> | started: <date>
    - TODO.md            : plan + done-criteria + findings to resolve   [C-3PO]
    - .r2-debug/state.png: rendered state for bug #752               [R2]
    - docs/PROPOSAL_x.md : source proposal                           [Padmé]

Keep it one line per artifact. It's a table of contents, not a log.

## Rules
- Reference artifacts BY PATH between agents — never paste a file's contents into
  a handoff message. The next agent reads the path.
- If you produce a durable artifact, append it to MANIFEST.md. If you consume a
  handoff, read MANIFEST.md first so you don't miss something upstream produced.
- Terse payloads (status lines, routing, short handoffs) stay inline — do NOT
  create a file for them.
- ./.council/ and ./.r2-debug/ are scratch — gitignored, safe to delete between
  runs. Nothing here is a deliverable.
- One run = one ./.council/. Starting a fresh task? The starter clears or
  re-initialises it so stale artifacts don't leak into the new run.

## Run diff snapshot — ALWAYS capture what the council changed
Edits are auto-approved (no per-edit prompt), so the run diff is how the human
sees exactly what the council touched. It is mandatory, not optional.

R2 (the only Bash agent) runs these. They use ONLY `git diff` + `git merge-base`
— both already permitted — so the snapshot never prompts and never fails on a
dirty index (do NOT use `git stash create`; it chokes on a stale index):

  At run START — right after `mkdir -p ./.council`, BEFORE any edit — record any
  pre-existing uncommitted work so it can be told apart from the council's edits:
      git diff "$(git merge-base HEAD origin/main)" > ./.council/baseline.patch

  At run END — after the last edit, before reporting — write the branch delta:
      git diff "$(git merge-base HEAD origin/main)" > ./.council/run.diff
      git diff --stat "$(git merge-base HEAD origin/main)"   # diffstat for report

`run.diff` is the full diff of the working branch vs origin/main (committed +
uncommitted) — a real patch (apply/revert with `git apply`). On a fresh task
(`baseline.patch` empty) it is EXACTLY the council's changes. If you started a run
on top of pre-existing uncommitted WIP, `baseline.patch` is non-empty and `run.diff`
includes that WIP too — diff the two to isolate the council's net change.

`run.diff` is a durable artifact: add it to MANIFEST.md. Yoda's final report MUST
include a line:
    DIFF: ./.council/run.diff (<N files, +A/-B>)
so every run ends with a one-glance summary AND a reviewable patch — the
visibility backstop for auto-approved edits.
