---
description: Draft a proposal with Padmé then cold-review with Windu — or review an existing proposal doc directly
disable-model-invocation: true
argument-hint: <issue number/URL, a feature description, or path to an existing proposal .md>
allowed-tools: Bash(gh issue view:*), Bash(test:*), Bash(cat:*), Bash(grep:*), Bash(printf:*), Bash(echo:*)
---

## Input detection (resolved at load time — plain text, not executed by any agent)
Existing-doc check:
!`printf '%s' "$ARGUMENTS" | grep -qiE '\.(md|markdown|txt)$' && test -f "$ARGUMENTS" && echo "EXISTING_DOC: $ARGUMENTS" || echo "NOT_A_DOC"`

Issue context (only meaningful if the above is NOT_A_DOC and the arg is an issue):
!`gh issue view "$ARGUMENTS" --comments 2>/dev/null || echo "NO_ISSUE_FETCHED"`

## Routing
Look at the detection block above and take ONE path:

PATH A — EXISTING DOC ("EXISTING_DOC: <path>" appeared):
  I already have a proposal. Skip Padmé entirely — there is nothing to draft.
  Use the **windu** subagent to cold-review the doc at that path. He returns
  BLOCKER/HIGH/MED gaps against the pre-ship gate, what's covered, and a final
  verdict line (READY: yes | no | conditional). Show me his verdict.
  - If READY: yes  -> tell me it's clear to run `/council <path>`.
  - If not         -> list exactly what the doc must add. I'll edit and re-run.

PATH B — ISSUE or FEATURE TO SHAPE (no existing doc):
  This is planning only — no code gets written. Triage, then draft + review.

  Phase 0 — TRIAGE (first):
    - Fetchable issue (context fetched above) -> enough; draft.
    - Described feature with substance        -> enough; draft, front-load
      clarifying questions in turn one.
    - VAGUE (no scope/criteria; or NO_ISSUE_FETCHED + thin free text) -> STOP.
      Ask a SHORT, SPECIFIC round first: scope in/out, trust boundaries touched
      (webhook/auth/payments/tenant data/upload), acceptance criteria,
      constraints. One round, then draft. Don't guess to look productive.

  Phase 1 — DRAFT (with me):
    Use the **padme** subagent to produce a structured proposal from the
    template, grounded in the real codebase (read-only). She works from the
    issue/feature context above — she has no Bash, so don't ask her to fetch
    anything. She probes the danger zones and saves to ./docs/PROPOSAL_<slug>.md.

  Phase 2 — COLD REVIEW:
    Use the **windu** subagent on the saved doc (path only — do NOT feed him the
    drafting conversation). He returns gaps + final verdict. Iterate the DOC
    until READY: yes, then it's ready for `/council ./docs/PROPOSAL_<slug>.md`.

NOTE: For the cleanest cold review (both paths), run Windu in a SEPARATE Claude
Code session pointed at the doc — zero drafting context leaks in. In-session is a
convenience; separate session is the gold standard.
