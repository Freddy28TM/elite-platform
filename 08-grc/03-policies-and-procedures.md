---
title: Policies and Procedures
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [08-grc/02-frameworks]
tools: [text editor]
lab-safe: yes
---

# Policies and Procedures

> After this lesson you can write a short policy that people can follow and an auditor can test.

## 1. Concept

| Document | Answers | Example |
|----------|---------|---------|
| Policy | What and why | Remote access must use strong authentication |
| Standard | How much | Ed25519 keys; password login disabled |
| Procedure | How, step by step | RHCSA module 08 |
| Guideline | Advice | Use a separate key for each device |

A policy is the traffic law, a standard is the speed limit, and a procedure is the driving lesson.

## 2. Why it matters

- **Defender's view:** rules agreed in advance remove arguments in an emergency.
- **Attacker's view:** rules that are too hard to follow get bypassed.

## 3. Essential tools

| Section | Purpose |
|---------|---------|
| Purpose and scope | Why it exists, and whom and what it covers |
| Roles | Who does what |
| Rules | Numbered, testable statements |
| Exceptions | Who may approve, for how long |
| Enforcement | What happens if it is ignored |
| Review | Owner, version, next date |

Use **must** for requirements and **should** for advice. Each rule should contain one testable idea.

## 4. Demonstration

| Weak | Better |
|------|--------|
| Use good passwords | Accounts must use a password manager and passwords of at least 15 characters |
| Patch regularly | Critical updates must be installed within 7 days of release |
| Be careful with client data | Target data must not be stored in a public repository |

### Law to consider

Policies must fit local law. Starting points for Kenya:

- **Data Protection Act, 2019:** lawful and limited processing, people's rights over their data, security safeguards, and breach notification. The Act sets a 72-hour period for notifying the Data Commissioner where there is a real risk of harm.
- **Computer Misuse and Cybercrimes Act, 2018:** offences including unauthorised access and interference.

Read the current official text and get legal advice for real decisions. This lesson is not legal advice.

## 5. Hands-on practice

1. Copy `templates/policy.md` and write an acceptable-use policy for your lab, with at most ten rules.
2. Write an access-control policy, and the procedure for one of its rules.
3. Ask someone to read it, and fix whatever they misunderstand.
4. For each rule, write how you would test it.

## 6. Verification

- [ ] Every rule can be tested with yes or no.
- [ ] There is an owner, version, and review date.

## 7. Check yourself

1. Where does "use Ed25519 keys" belong?
2. Why set an end date for exceptions?
3. What is wrong with a rule nobody can follow?

## 8. Ethics and safety note

Monitoring rules affect people's privacy. State what is monitored and why, and keep it proportionate.

## 9. Documentation

Commit with `grc: complete lesson 03 (policy)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Policy is out of date quickly | Contains technical detail | Move detail to a standard |
| Nobody reads it | Too long | Aim for two pages |

## Further reading

- kenyalaw.org, odpc.go.ke, NIST SP 800-12

## Answers

1. In a standard.
2. Otherwise a temporary exception becomes permanent.
3. People work around it, and learn to ignore the other rules too.
