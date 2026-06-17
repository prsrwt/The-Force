---
description: General code review using my strict review format
---
Read ~/.claude/rules/feedback_code_review_general.md and apply that exact ruleset and output format to review: $ARGUMENTS

If $ARGUMENTS looks like a commit SHA or git ref, review that commit's diff (git show <ref> or git diff <ref>^ <ref>). If it's a file path, review that file. If empty, review current uncommitted changes (git diff).

Before reviewing, capture the diff:
- Write the resolved diff (git diff / git show <ref> / file contents) to a temp file at .claude-review/diff-<timestamp>.tmp in the repo root.
- If the diff is large, read it from that temp file in chunks so no context is lost — never review a truncated diff. Review every chunk before producing findings.

Verify each issue against the actual code path before flagging. Output the findings in the per-finding format.

- The temp diff file is working scratch only. After the review completes, delete the .claude-review/*.tmp file. The final review output still goes to code-review-findings.md only if the OUTPUT is large; otherwise output the findings directly inline.
