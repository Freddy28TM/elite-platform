---
title: NIST CSF 2.0, ISO 27001, and CIS Controls
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [08-grc/01-risk-assessment]
tools: [framework documents]
lab-safe: yes
---

# NIST CSF 2.0, ISO 27001, and CIS Controls

> After this lesson you can say what each framework is for, and use one to find gaps.

## 1. Concept

A framework is a checklist written by many experienced people, so you do not have to remember everything.

| Framework | Nature | Question it answers |
|-----------|--------|---------------------|
| NIST CSF 2.0 | Voluntary outcomes | What should we achieve? |
| ISO/IEC 27001:2022 | Standard you can be certified against | How do we manage security, and prove it? |
| CIS Controls v8.1 | Prioritised actions | What should we do first? |

## 2. Why it matters

- **Defender's view:** a shared vocabulary makes gaps visible and budgets easier to explain.
- **Attacker's view:** a certificate does not stop an attack. Working controls do.

## 3. Essential tools

| CSF function | Meaning | Lab example |
|--------------|---------|-------------|
| Govern | Direction, roles, policy | `ETHICS-AND-LEGAL.md` |
| Identify | Know your assets and risks | Tool inventory, risk register |
| Protect | Safeguards | Hardening, SSH keys |
| Detect | Notice problems | Audit and Suricata rules |
| Respond | Act on incidents | Incident template |
| Recover | Restore | Backups, snapshots |

CSF **Tiers** describe how rigorous risk management is. **Profiles** compare where you are with where you want to be.

In ISO 27001, clauses 4 to 10 are the management system requirements, and Annex A lists 93 controls in four themes: organisational, people, physical, and technological. The **Statement of Applicability** records which controls apply and why.

CIS **Implementation Group 1** is the starting set for small organisations.

## 4. Demonstration

| CSF function | Now (0 to 4) | Target | Evidence | Gap | Next step |
|--------------|--------------|--------|----------|-----|-----------|
| Protect | 2 | 3 | SSH hardening notes | No patch schedule | Monthly update day |
| Recover | 1 | 3 | VM snapshots | No restore test | Test a restore this month |

The 0 to 4 scale is this course's own: none, informal, partly done, done, done and reviewed. It is not the CSF Tiers.

One control can serve several frameworks: a tested backup supports CSF Recover, an ISO 27001 backup control, and CIS Control 11.

## 5. Hands-on practice

1. Complete the gap table for all six functions of your lab.
2. Choose the three most useful gaps, using your risk scores.
3. Download CIS Controls v8.1 and mark which Implementation Group 1 safeguards you meet.

## 6. Verification

- [ ] Every "now" score points to evidence.
- [ ] My three priorities link to risks in my register.

## 7. Check yourself

1. Which function was added in CSF 2.0?
2. Can an organisation be ISO-certified against NIST CSF?
3. Why not simply apply every control?

## 8. Ethics and safety note

Score honestly. ISO standards are copyrighted, so do not copy their text into this repository.

## 9. Documentation

Commit with `grc: complete lesson 02 (frameworks)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Too much to do | Trying everything at once | Start with CIS Implementation Group 1 |
| Scores are disputed | No evidence | Score only what you can show |

## Further reading

- nist.gov/cyberframework, iso.org/standard/27001, cisecurity.org/controls

## Answers

1. Govern.
2. No. ISO certification is for ISO standards; CSF is voluntary guidance.
3. Controls cost time and money. Choose those that treat real risks.
