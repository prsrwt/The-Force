# Proposal: <concise title>

> Status: DRAFT | IN REVIEW | READY
> Issue / source: <#786 or URL or "feature: …">
> Author: Padmé (drafted with <you>)  ·  Reviewer: Windu

## 1. Goal
<One paragraph. What are we building and WHY. The problem first, then the
intended outcome. If you can't state the problem in two sentences, the scope
isn't clear enough yet.>

## 2. Scope
**In scope**
- <concrete deliverable>
- <concrete deliverable>

**Out of scope** (explicit — this is half the value of the doc)
- <thing a reader might assume is included but isn't>
- <deferred-to-later item>

## 3. Design
<The approach, grounded in REAL files. Reference actual paths:
`src/...`, not invented modules. Describe the change at the level a reviewer
needs to judge it — data flow, key functions/modules touched, new vs modified.
Include a short "why this over the alternative" if a real fork existed.>

Key files touched:
- `path/to/file.ts` — <what changes>
- `path/to/other.ts` — <what changes>

## 4. Trust boundaries touched
<Tick all that apply — this drives whether /council runs Obi-Wan security review.>
- [ ] Webhook / external callback
- [ ] Authentication / authorization
- [ ] Payments (Stripe)
- [ ] Multi-tenant data access
- [ ] File upload / external input
- [ ] None of the above

## 5. Guards & invariants  (the checklist that MUST hold)
<For each boundary touched, state the guard AND how it's enforced. "We'll
validate input" is not a guard; "reject if `X-Signature` fails HMAC verify,
before any DB write, in `webhookHandler.ts`" is. Omit a row only if genuinely
N/A — and say why.>

- **Auth / verification:** <who is verified, how, and BEFORE which side effects>
- **Idempotency / retries:** <is reprocessing the same event safe? key = ?>
- **Tenant isolation:** <org/tenant scope enforced on every read AND write path?>
- **Failure & rollback:** <partial-failure behavior; is state left consistent?>
- **Input validation:** <what's validated/sanitised; size & shape limits>
- **Observability:** <how we'll know it broke in prod — logs/metrics/alerts>
- **Data / PII:** <sensitive-field handling, logging, retention>

## 6. Acceptance criteria  (testable — each becomes a verification)
- [ ] <observable, checkable condition>
- [ ] <observable, checkable condition>
- [ ] <edge case / failure-path condition>

## 7. Verification commands
<How each criterion is proven. Real commands R2/Anakin can run.>
- `npm test -- <suite>` — covers criteria 1, 2
- `npm run typecheck`
- <repro script / manual step if unavoidable, with expected output>

## 8. Rollout
- **Order:** <migrations before code? flag first?>
- **Migration safety:** <reversible? backfill needed? downtime?>
- **Backward compatibility:** <existing clients/data unaffected because …>
- **Feature flag / kill switch:** <if any>

## 9. Open questions
<Anything still undecided. Do NOT paper these over to look finished — an honest
open question is cheaper now than a wrong assumption in code. Windu treats a
load-bearing item left here as a BLOCKER.>
- <question> — <who decides / what info is needed>

---
<!-- Windu fills this on review; leave blank in draft -->
## Review verdict (Windu)
    READY: yes | no | conditional
    BLOCKERS: <or none>
    BEFORE_WORK_STARTS: <or none>
