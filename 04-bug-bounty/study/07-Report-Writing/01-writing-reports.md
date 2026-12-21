---
title: Writing a Report a Triager Accepts
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/06-Vulnerability-Validation/01-confirming-impact]
tools: [a text editor]
lab-safe: yes
---

# Lesson 01: Writing a Report a Triager Accepts

> After this lesson you can write a vulnerability report that a triager can reproduce in minutes and act on, with the right structure, evidence, impact, and tone.

## 1. Concept

A report is a persuasive, technical document with one job: let someone who has never seen your work **reproduce the issue and understand why it matters**. It is the deliverable — the hacking is only the research behind it.

The standard structure:

| Section | Answers |
|---------|---------|
| Title | What and where, in one line |
| Summary | The issue and its impact in two or three sentences |
| Severity | CVSS vector + rating |
| Steps to reproduce | Numbered, exact, copy-pasteable |
| Proof of concept | The minimal request/response or screenshot, redacted |
| Impact | What an attacker can do, and to whom |
| Remediation | The fix for the root cause |
| References | OWASP/CWE links |

## 2. Why it matters

- **Defender's view:** the report is what the engineer reads at 2am. Name the root cause and the fix, not just the symptom.
- **Attacker's view:** reproducibility and accurate impact are what get a report accepted and well paid. Over-claiming severity is the fastest way to lose a triager's trust.

## 3. The qualities of a good report

| Quality | Means |
|---------|-------|
| Reproducible | Steps work verbatim, from a clean state |
| Minimal | Fewest steps that prove it |
| Accurate | Impact claimed = impact shown |
| Scoped | Only in-scope assets; policy rules respected |
| Redacted | No real tokens, no third-party data |
| Actionable | A concrete remediation of the cause |

## 4. Demonstration

A worked example from the Stage 3 basket IDOR:

```markdown
## Title
IDOR: any authenticated user can read any user's basket via /rest/basket/{id}

## Summary
The basket endpoint returns a basket by id without verifying it belongs to
the authenticated user. Any logged-in user can read any other user's basket
contents by changing the id.

## Severity
CVSS:3.1/AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N — 6.5 (Medium)

## Steps to reproduce
1. Register two accounts, A and B. Add an item to B's basket.
2. Log in as A; capture A's bearer token.
3. Send: GET /rest/basket/<B's basket id>  with Authorization: Bearer <A token>
4. Observe B's basket contents in the response.

## Proof of concept
Request/response pair attached (tokens redacted). Response shows B's product
names while authenticated as A.

## Impact
Confidentiality breach: any user can enumerate and read all users' baskets,
exposing purchasing data. No special privilege required beyond a free account.

## Remediation
Enforce object-level authorization: verify the basket's owner equals the
authenticated user id before returning it. Do not rely on the UI hiding ids.

## References
OWASP A01:2021 Broken Access Control; CWE-639.
```

Notice: impact matches what was shown (read, not write → C:H, I:N), the fix addresses the cause, and nothing real is leaked.

## 5. Hands-on practice

1. Using `12-templates/bug-report.md`, write a full report for one of your Stage 3–6 findings.
2. Have someone (or yourself, a day later) reproduce it using only your steps. Fix anything unclear.
3. Write the remediation as a root-cause fix, not "validate input".
4. Draft a second report that over-claims impact, then correct it — learn to feel the difference.

## 6. Verification

- [ ] A stranger could reproduce my issue from the steps alone.
- [ ] Claimed impact equals demonstrated impact.
- [ ] The remediation fixes the cause.
- [ ] No real tokens or third-party data appear.

## 7. Check yourself

1. Why is reproducibility the single most important property?
2. Why does over-claiming severity backfire?
3. Why remediate the root cause rather than the symptom?
4. What must never appear in a PoC?

## 8. Ethics and safety note

Reports often contain sensitive detail; share them only through the program's official channel, and never publicly before disclosure is permitted. Redact all tokens and any third-party data. Respect coordinated-disclosure timelines.

## 9. Documentation

Keep your drafts in the target's local reports folder (git-ignored). Commit only sanitised teaching examples:

```bash
git add -A && git commit -m "bugbounty: complete C.07 lesson 01 (report writing)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Report marked "cannot reproduce" | Missing a setup step | Reproduce from a clean account yourself |
| Marked "informational" | Impact not shown | Demonstrate concrete impact, or accept the rating |
| Marked duplicate | Known issue | Check policy/known-issues before submitting |

## Further reading

- Program disclosure guidelines; FIRST CVSS; CWE database; good public disclosed reports

## Answers

1. If the triager can't reproduce it, they can't verify or fix it, so it gets closed regardless of truth.
2. Triagers downgrade and distrust inflated reports, hurting this and future submissions.
3. Fixing the symptom leaves the class open; the cause fix prevents recurrence.
4. Real session tokens, credentials, or any third-party/user data.
