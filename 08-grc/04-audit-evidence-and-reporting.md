---
title: Audit Evidence and Reporting
status: draft
level: intermediate
time: 75 min
created: 2026-12-19
prerequisites: [08-grc/03-policies-and-procedures]
tools: [text editor, sha256sum]
lab-safe: yes
---

# Audit Evidence and Reporting

> After this lesson you can test a control, keep evidence, and write a finding that leads to a fix.

## 1. Concept

An **audit** compares what is said with what is done. It is like checking a restaurant: read the cleaning schedule, then look at the kitchen.

| Question | Meaning |
|----------|---------|
| Is the control well designed? | Would it work if followed? |
| Does it operate? | Was it followed through the whole period? |

Good evidence is relevant, reliable, sufficient, and dated. From weakest to strongest: someone says so, a document, you watch it, you repeat it yourself.

## 2. Why it matters

- **Defender's view:** audits find controls that quietly stopped working.
- **Attacker's view:** the gap between paper and practice is an opening.

## 3. Essential tools

| Finding part | Question |
|--------------|----------|
| Criteria | What should happen? |
| Condition | What did you find? |
| Cause | Why? |
| Effect | So what? |
| Recommendation | What would fix the cause? |

## 4. Demonstration

**Control:** SSH password login must be disabled.

**Test on your VM:**

```bash
mkdir -p ~/audit && cd ~/audit
{ date -u; hostname; sudo sshd -T | grep -i '^passwordauthentication'; } | tee ssh-test.out
sha256sum ssh-test.out > ssh-test.sha256
```

**Finding:**

> **Criteria:** the access standard requires password login to be disabled on every server.
> **Condition:** 1 of 4 servers tested on 19 December 2026 allowed it.
> **Cause:** the server was built by hand, without the hardening step.
> **Effect:** passwords on that server can be guessed remotely.
> **Recommendation:** disable it now, and add the setting to the build procedure.
> **Rating:** medium. **Owner:** server administrator. **Due:** 9 January 2027.

The figures are an example. The recommendation fixes the cause as well as the one server.

## 5. Hands-on practice

1. Choose five rules from your policies and write a test for each.
2. Run the tests on your lab and keep dated evidence.
3. Write one full finding.
4. Write a one-page report: scope, method, summary, findings, and limits.

## 6. Verification

- [ ] Another person could repeat my tests and get the same result.
- [ ] My report says what I did not test.

## 7. Check yourself

1. Why is a screenshot of one setting weak evidence for a whole year?
2. Why should people not audit their own work?
3. What is wrong with "be more careful" as a recommendation?

## 8. Ethics and safety note

Report what you found, even when it is unwelcome. Collect as little personal data as possible, and protect the evidence.

## 9. Documentation

Commit with `grc: complete lesson 04 (audit)`. Keep real evidence out of git.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Finding is disputed | Opinion instead of evidence | Quote the criteria and the test result |
| Same finding next year | Only the symptom was fixed | Address the cause |

## Further reading

- NIST SP 800-53A, ISO 19011

## Answers

1. It shows one moment, not continued operation.
2. They may miss, or excuse, their own mistakes.
3. It cannot be tested and does not address the cause.
