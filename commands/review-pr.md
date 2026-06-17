---
description: Review a PR using my strict review format
---
Read ~/.claude/rules/feedback_code_review_format.md and apply that exact ruleset and output format to review this PR: $ARGUMENTS

Steps:
1. Run `gh pr view $ARGUMENTS` and `gh pr diff $ARGUMENTS` to read the description and diff.
2. Capture the full PR diff:
   - Write `gh pr diff $ARGUMENTS` output to a temp file at .claude-review/pr-<number>-diff-<timestamp>.tmp in the repo root.
   - If the diff is large, read it from that temp file in chunks and review every chunk before producing findings — never review a truncated diff.
3. For each potential issue, verify the code path actually behaves as you claim before flagging it — do not report unverified findings.
4. Output findings in the per-finding format, then the consolidated concise general message.
If this PR was reviewed before, first label each prior finding Fixed/Not Fixed/Partially Fixed and review only new commits.

- The temp diff file is working scratch only. After the review completes, delete the .claude-review/*.tmp file. The final review output still goes to pr-review-findings.md only if the OUTPUT is large; otherwise output the consolidated message inline.
