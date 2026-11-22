---
title: Rules of Engagement and Your First SCOPE.md
status: draft
level: beginner
time: 60 min
created: 2026-11-22
prerequisites: [01-docs/ETHICS-AND-LEGAL.md]
tools: [a text editor, a web browser]
lab-safe: yes
---

# Rules of Engagement and Your First SCOPE.md

> After this lesson you can read a bug bounty policy, decide whether you may test, and record the rules in a `SCOPE.md`. This lesson sends no traffic to anyone.

## 1. Concept

A **bug bounty program** is a public invitation from a company: *"you may test these things, in these ways, and we will reward valid reports."* The invitation has limits. Those limits are the **scope** and the **rules of engagement**.

Analogy: a locksmith is hired to test the locks on your front door. That does not allow testing your neighbor's door, or breaking a window. Scope is which doors; rules are how.

## 2. Why it matters

- **Defender's view:** programs write rules to protect their customers and their servers from harm.
- **Attacker's view:** an attacker ignores the rules. A researcher who ignores them is no longer a researcher in the eyes of the law.
- **Your view:** reading the policy is the cheapest way to avoid wasted effort (out-of-scope reports earn nothing) and legal risk.

## 3. Essential commands

This lesson is mostly reading. You need only:

| Command | What it does |
|---------|--------------|
| `less FILE` | Read a file page by page (`q` quits) |
| `cp SRC DEST` | Copy a file |
| `nano FILE` | Edit a file |
| `date +%F` | Print today's date |

## 4. Demonstration

Look at how a real, public program records its rules. This repository keeps notes for the HackerOne program:

```bash
less 04-bug-bounty/targets/01-active/hackerone/scope.md
```

Notice three kinds of information:

- **In-scope assets:** the exact hostnames you may test.
- **Rules:** for example, a header you must send on every request, and "no DoS or aggressive scanning".
- **What is not said:** whether automated tools are allowed. A missing answer means *ask*, not *assume yes*.

## 5. Hands-on practice

1. Copy the template to a scratch file (it is not tied to any target):

   ```bash
   cp 12-templates/target-scope.md ~/scratch-scope.md
   nano ~/scratch-scope.md
   ```

2. In a browser, open the **official policy page** of one public program you are interested in.
3. Fill in every section of `~/scratch-scope.md`:
   - Copy the in-scope and out-of-scope lists **exactly**.
   - Answer every line under *Rules that change how I work*. If the policy does not say, write `unclear: ask`.
4. Make a go / no-go decision and write one sentence explaining it.
5. Do **not** send any traffic to the program. This is a reading exercise.

## 6. Verification

- [ ] My `SCOPE.md` copy has no empty lines under *Rules that change how I work*.
- [ ] I noted whether automation and AI tools are allowed.
- [ ] I can say, in one sentence, why I decided go or no-go.

## 7. Check yourself

Decide for each case: **allowed**, **not allowed**, or **ask first**.

1. A program lists `app.example.com` in scope. You find `admin.example.com` linked from the app. May you test it?
2. The policy says "automated scanning is prohibited". May you run a vulnerability scanner at a slow rate?
3. You can view another user's invoice by changing a number in the URL. What do you do next?
4. The policy is silent on whether you may create test accounts. What do you do?
5. A friend says a company's site is "wide open" and that you should test it. The company has no program. May you?

## 8. Ethics and safety note

If you ever send a request to something out of scope, stop, write down what happened, and tell the program if it affected them. Being honest quickly is always better than hiding it.

## 9. Documentation

Keep your filled copy as a private reference. Do **not** commit it if it names a program that has not made its scope public. Then record the lesson:

```bash
git add -A && git commit -m "bugbounty: complete lesson 00 rules of engagement"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| The policy is long and confusing | Programs bundle rules, legal terms, and scope | Read it in order: scope, then rules, then exclusions, then legal |
| Two pages disagree | Policy changed, or one page is out of date | Use the platform's official page; ask the program when unsure |

## Further reading

- Your program's own policy page (it is the authority)
- `01-docs/ETHICS-AND-LEGAL.md`

## Answers

1. **Ask first.** It is not listed. Linking to it does not put it in scope. Do not touch it until the program confirms.
2. **Not allowed.** "Prohibited" covers slow scanners too.
3. **Stop at proof.** Record that the bug exists (redact the other user's details), do not read more data, and report it.
4. **Ask first.** Silence is not permission. Use the program's official contact.
5. **Not allowed.** No permission means no testing, however weak the site looks.
