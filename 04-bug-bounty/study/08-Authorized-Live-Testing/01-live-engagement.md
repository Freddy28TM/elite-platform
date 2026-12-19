---
title: Running a Live Engagement Safely
status: draft
level: advanced
time: 180 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/07-Report-Writing/01-writing-reports, 01-docs/ETHICS-AND-LEGAL.md]
tools: [burpsuite, the repo recon scripts]
lab-safe: yes
---

# Lesson 01: Running a Live Engagement Safely

> After this lesson you can take a public program from policy to submitted report without leaving scope, overloading anything, or breaking a rule.

## 1. Concept

A **live engagement** is authorised testing of a real target under a published policy. The skills are the same as in the lab; the difference is that mistakes now affect real users and carry real legal weight. The whole engagement is a loop guarded by scope and pacing.

## 2. Why it matters

- **Defender's view:** responsible researchers who stay in scope and report clearly are an extension of your security team. The ones who don't are an incident.
- **Attacker's view:** your reputation (and legal safety) rides on conduct, not just on finding bugs. One out-of-scope action can end a career.

## 3. The engagement workflow

| Phase | Action | Guard |
|-------|--------|-------|
| 1. Read policy | Scope, exclusions, automation/AI rules, rate limits, required headers | Written in `SCOPE.md` |
| 2. Go / no-go | Decide and record why | If unclear, ask the program; wait |
| 3. Passive recon | Stage 5 lesson 01 | Filter to scope |
| 4. Active recon | Stage 5 lesson 02 | Throttle; in-scope only |
| 5. Test | Stage 3–4 techniques | Minimal; stop at proof |
| 6. Validate | Stage 6 | Reproduce, score |
| 7. Report | Stage 7 | Official channel only |
| 8. Follow up | Answer triager questions | Professional tone |

## 4. Demonstration

A pre-flight checklist you fill in before sending a single request to a real target:

```text
Program:            __________________________
Policy URL:         __________________________
In-scope assets:    __________________________
Out-of-scope:       __________________________
Automated tools?    [ ] allowed  [ ] forbidden
AI tools/agents?    [ ] allowed  [ ] forbidden
Rate limit:         __________________________
Required header:    X-Bug-Bounty: ____________
Test accounts OK?   [ ] yes  how many: _______
Excluded classes:   (DoS, social eng, physical, ...)
GO / NO-GO:         __________  reason: ______
```

The repo's `./11-scripts/new-target.sh <domain> <policy-url>` creates the `SCOPE.md` from `12-templates/target-scope.md` and refuses to let you skip reading the policy. The recon scripts refuse to run without a scope file. Use them.

Pacing in practice: throttle every tool (Stage 5), test one thing at a time, and if anything looks like it's affecting availability, **stop immediately**. Add any required header (some programs mandate `X-Bug-Bounty: <username>`) to every request, including in Burp's match-and-replace.

## 5. Hands-on practice

*No real traffic required to pass this lesson — the deliverable is correct process.*

1. Choose a real public program and read its full policy.
2. Run `./11-scripts/new-target.sh` and complete `SCOPE.md` and the checklist above.
3. Write your go/no-go decision and its reason.
4. Write the exact throttle settings and required header you would use.
5. Only if your decision is GO and the policy permits it, begin passive recon — nothing active until scope is filtered and rules are confirmed.

## 6. Verification

- [ ] `SCOPE.md` records scope, exclusions, automation/AI rules, rate limit, and any required header.
- [ ] I have a written go/no-go decision.
- [ ] My tooling plan is throttled and in-scope.
- [ ] I know exactly what I will do if I find real user data (stop, redact, report).

## 7. Check yourself

1. What do you do when the policy is ambiguous about a rule?
2. Why add a required header in Burp's match-and-replace, not just by hand?
3. What is the single most important thing to do if the target's service degrades?
4. Why is "I would have reported it" not a defence for out-of-scope testing?

## 8. Ethics and safety note

This stage is where the one rule is tested for real: **only test what the written scope permits.** Leaving scope, ignoring an automation/AI prohibition, running anything DoS-like, or touching real user data can be a crime and voids any safe-harbour protection. If in doubt, don't — ask the program and wait. Keep all captured data secret and delete it when the report closes.

## 9. Documentation

Keep `SCOPE.md`, the checklist, and findings in the target's **local** folder (git-ignored). Commit sanitised process notes only:

```bash
git add -A && git commit -m "bugbounty: complete C.08 lesson 01 (live engagement)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Unsure if an asset is in scope | Ambiguous policy | Treat as out of scope; ask the program |
| Required header forgotten on some requests | Manual only | Set Burp match-and-replace for all traffic |
| Getting 429 / blocks | Too fast | Lower rate; respect their limit |

## Further reading

- The program's policy and safe-harbour statement; `01-docs/ETHICS-AND-LEGAL.md`; disclose.io

## Answers

1. Treat the stricter interpretation as binding, ask the program through its official channel, and wait for the answer before acting.
2. So every request carries it automatically; a missing header on even one request can breach the rules or lose you credit.
3. Stop testing immediately; availability impact is harmful and forbidden.
4. Authorisation must exist before you act; intent to report does not grant access and does not undo an unauthorised-access offence.
