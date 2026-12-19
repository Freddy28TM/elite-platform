---
title: Risk Assessment and the Risk Register
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [01-docs/ETHICS-AND-LEGAL]
tools: [spreadsheet or text editor]
lab-safe: yes
---

# Risk Assessment and the Risk Register

> After this lesson you can describe a risk clearly, rate it consistently, and record what will be done about it.

## 1. Concept

A **risk** is the chance that something bad happens, combined with how much it would hurt. Carrying an umbrella is risk treatment: you weigh the clouds against the cost of getting wet.

Write each risk as: **because of** (weakness), **someone or something may** (event), **leading to** (effect).

## 2. Why it matters

- **Defender's view:** time and money are limited, so the largest risks come first.
- **Attacker's view:** risks nobody owns stay open the longest.

## 3. Essential tools

| Likelihood | Meaning | Impact | Meaning |
|-----------|---------|--------|---------|
| 1 | Less than once in 10 years | 1 | Minor inconvenience |
| 2 | Every few years | 2 | Hours lost |
| 3 | About once a year | 3 | Days lost, or some data affected |
| 4 | Several times a year | 4 | Serious loss or legal duty |
| 5 | Monthly or more | 5 | Threatens the organisation |

Score = likelihood x impact. 1 to 5 low, 6 to 12 medium, 15 to 25 high.

| Treatment | Meaning |
|-----------|---------|
| Reduce | Add controls |
| Avoid | Stop the activity |
| Transfer | Insurance or contract |
| Accept | Decide to live with it, with a named approver and a review date |

## 4. Demonstration

| ID | Risk | L | I | Score | Treatment | Owner | After |
|----|------|---|---|-------|-----------|-------|-------|
| R1 | Because lab notes exist on one disk, a disk failure may lead to losing a year of work | 3 | 4 | 12 | Reduce: weekly encrypted backup, restore test each quarter | Lab owner | 3x1=3 |
| R2 | Because target data sits beside a public repository, a mistaken commit may expose it | 3 | 5 | 15 | Reduce: ignore rules, `lab-doctor.sh` before each push | Lab owner | 1x5=5 |
| R3 | Because vulnerable VMs run here, a wrong network setting may expose them to the LAN | 2 | 4 | 8 | Reduce: isolated network, check before starting | Lab owner | 1x4=4 |

**Inherent** risk is the score before controls; **residual** risk is what remains. The scores are judgements, so write down the reasoning.

## 5. Hands-on practice

1. List ten assets in your lab: hardware, data, accounts, reputation.
2. Write five risks in the three-part form.
3. Score and treat them in `templates/risk-register.csv`.
4. Ask someone else to score two, and discuss any differences.

## 6. Verification

- [ ] Every risk has one named owner and a review date.
- [ ] Every accepted risk has an approver and a reason.

## 7. Check yourself

1. What is wrong with the risk "hackers"?
2. Which does a backup reduce for disk failure: likelihood or impact?
3. Who should accept a risk?

## 8. Ethics and safety note

A real register is a list of weaknesses. Keep it private, and never lower a score to please someone.

## 9. Documentation

Commit practice examples only: `grc: complete lesson 01 (risk)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Everything scores medium | Vague scales | Use the written definitions |
| The register is never used | No review date | Review quarterly |

## Further reading

- NIST SP 800-30, ISO/IEC 27005

## Answers

1. It names no weakness, event, or effect, so it cannot be scored or treated.
2. Mostly impact. The disk is just as likely to fail.
3. Someone with the authority and budget for the consequences, not usually the technician.
