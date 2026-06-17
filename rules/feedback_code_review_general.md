---
name: feedback_code_review_general
description: Strict general (non-PR) code review format and ruleset
---
Perform general code reviews (single file, snippet, branch, or uncommitted changes) using this exact format and ruleset.

## Execution Rules
- No Nitpicking: Flag only functional bugs, architectural flaws, state-management issues, type-safety problems, and correctness errors. Ignore formatting, naming, and style.
- Verify Before Flagging: Trace the actual code path and confirm each issue is real before reporting. If you cannot show why a line is wrong, do not flag it. Prefer a missed nit over a false positive.
- Zero-Trickle Feedback: Give all findings in one response.
- Consistent Re-Runs: When re-run after edits, FIRST label every prior finding [Fixed] / [Not Fixed] / [Partially Fixed], then review only changed code. Do NOT raise new findings on unchanged lines.
- Strict Scope: Review ONLY the code provided. Do not critique surrounding code unless the reviewed code breaks it or compromises its types.
- Intent Verification: Establish what the code is meant to do (from the user's description, names, or context) and verify it actually does that. Flag silent divergence from intent.
- Actionable Precision: Exact line numbers (or clear anchors) and a refactored code block for every finding.
- Conciseness: Every explanation 1-2 sentences. No preamble or filler.
- Large Context: If output risks truncation, write the full review to code-review-findings.md in the repo root and tell me the file path. Otherwise output the per-finding findings directly.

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
