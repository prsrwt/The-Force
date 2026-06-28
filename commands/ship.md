---
description: After the council passes, produce a PR title + description (markdown) for ME to copy — never opens or pushes anything
disable-model-invocation: true
argument-hint: [optional: extra context]
allowed-tools: Bash(git status:*), Bash(git log:*), Bash(git diff:*), Bash(git branch:*)
---

## Pre-ship state (read-only git, fetched at load time)
- Branch & status: !`git status -sb`
- Base check: !`git rev-parse --verify origin/main >/dev/null 2>&1 && echo "origin/main OK" || echo "WARNING: origin/main not found — commit/diff ranges below may be unreliable; confirm base before trusting the PR text"`
- Commits vs main: !`git log --oneline origin/main..HEAD 2>/dev/null || echo "(could not compute origin/main..HEAD — base missing)"`
- Changed files: !`git diff --name-only origin/main...HEAD 2>/dev/null || echo "(could not compute branch diff — base missing)"`

## ABSOLUTE RULE
This command OUTPUTS TEXT ONLY. It must NEVER push, never run `gh pr create` or
any `gh` write, never commit, never comment, never post anywhere. You generate a
PR title and description as markdown for ME to copy and use myself. Creating the
PR is something I do by hand, always. Do not offer to open it. Do not ask. Just
produce the text and stop.

## Gate — don't draft a PR for incomplete work
Read ./.council/TODO.md. Confirm all Definition-of-Done boxes are checked and no
unresolved "Findings to resolve" remain. If anything is outstanding, STOP and
list what's left — do not draft a PR. (No TODO.md? Say so and ask me to confirm
the change is review-passed before continuing.)

## Produce the PR text (markdown, for me to copy)
Derive it from ./.council/TODO.md, the proposal (./docs/PROPOSAL_*.md if present),
and the commits/diff above. Paraphrase — don't dump raw diff. Output exactly:

### PR Title
<conventional-commit style, <=70 chars, e.g. "feat(giftaid): GASDS ceiling cap per post-2017 rules">

### PR Description
```markdown
## Summary
<2-4 sentences: what this PR does and why>

## Changes
- <key change, grounded in real files>
- <key change>

## Trust boundaries & guards
<if a boundary was touched: name the guard + how it's enforced; else "None.">

## Testing
- <verification commands that pass, from the TODO>
- Review: Anakin <gate>; Obi-Wan <verdict, if run>

## Notes
<migrations, rollout, flags, follow-ups — or "None">
```

Match the tone/structure of ~/.claude/rules/feedback_code_review_format.md.
After the markdown, stop. Do not take any action with it.
