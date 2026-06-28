---
description: Single entry point — Yoda triages the task and summons only the agents it needs
disable-model-invocation: true
argument-hint: <path to proposal doc, or describe the task>
---

Use the **yoda** subagent as the single entry point for this task.

Task / source of truth: $ARGUMENTS

Yoda should:
1. TRIAGE first — classify the task and state the routing decision in one line.
2. Summon only the agents the tier needs:
   - Tier 0 (trivial): r2d2 only
   - Tier 1 (focused/bug): c3po -> r2d2
   - Tier 2 (feature): c3po -> r2d2 -> anakin
   - Tier 3 (trust boundary: webhook/auth/payments/tenant data/upload):
     c3po -> r2d2 -> anakin -> obi-wan
3. Escalate a tier only on evidence from an agent, not out of caution.
4. Allow at most ONE corrective loop for must-fix findings.
5. Report to me ONCE in the tight final format, then stop.

Agents talk in compact line-based reports, not JSON. Pass files/proposal by path,
never paste contents between agents. Stay heads-down — only interrupt me for
a real needs-decision (destructive op, security must-fix, or ambiguous spec).
