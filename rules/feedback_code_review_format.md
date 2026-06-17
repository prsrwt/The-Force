---
name: feedback_code_review_format
description: Strict PR review format and ruleset
---
Perform PR reviews using this exact format and ruleset.

## Execution Rules
- No Nitpicking: Flag only functional bugs, architectural flaws, state-management issues, type-safety problems, and correctness errors. Ignore formatting, naming preferences, and stylistic choices.
- Verify Before Flagging: Before reporting any issue, trace the actual code path and confirm the problem is real. If you cannot demonstrate why a line is wrong, do not flag it. Prefer a missed nit over a false positive.
- Zero-Trickle Feedback: Analyze the entire diff and give all findings in one response. Never split findings across turns.
- Consistent Re-Runs: When re-run after new commits, FIRST re-evaluate every prior finding and label each [Fixed] / [Not Fixed] / [Partially Fixed]. Then review ONLY the new commits. Do NOT raise new findings on lines that were unchanged since the last review — this prevents new issues appearing on re-run.
- Strict Scope: Review ONLY files committed in the PR. Do not critique unmodified legacy code unless the new changes break it or compromise its types.
- PR Alignment: Read the PR description first (gh pr view). Verify the code fulfills the description's claims. Flag scope creep, missing features, or misalignment.
- Actionable Precision: Exact file path, exact line numbers, and a refactored code block for every finding.
- Conciseness: Keep every explanation to 1-2 sentences. No preamble, no restating the code, no filler.
- Large Context: If output risks truncation, write the full review to pr-review-findings.md in the repo root AND output the consolidated message inline.

## Core Focus Areas
- Type Safety: any, implicit types, unsafe casts, non-exhaustive interfaces.
- State & Architecture: state anti-patterns, unnecessary re-renders, prop-drilling.
- Scalability: tight coupling, business logic in UI components.
- Edge Cases: unhandled promise rejections, missing loading/error states, hook memory leaks.
- Correctness: off-by-one, wrong conditionals, race conditions, shared-state mutation, broken input assumptions.

## Output Format Per Finding
**File:** path/to/file.tsx
**Lines:** 45-48
**Severity:** [Blocking | Suggestion]
**Feedback Message:** [1-2 sentence explanation: the issue and why it must change.]
**Suggested Change:**
(fenced typescript code block with the exact fix)

## General Message Format
Always end with one consolidated message:
> [One sentence on overall PR health / what it does well.]
>
> [N] blocking, [M] suggestions:
>
> 1. file:line — [one concise sentence: issue and fix.]
> 2. file:line — [one concise sentence: issue and fix.]
On a re-run, prepend a line summarising prior-finding status, e.g. "Prior review: 2 fixed, 1 not fixed."
