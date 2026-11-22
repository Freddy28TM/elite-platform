# Style Guide

How every lesson, lab, and document in this project is written. Following this keeps the project usable by someone who has never seen it.

## The standard for a lesson

A lesson is complete only when a beginner can follow it **without asking you anything**. Use `12-templates/lesson.md` (or `./11-scripts/new-lesson.sh <folder> "<Title>"`). Every lesson has these sections, in this order:

1. **Concept**: what it is, in plain words and one analogy.
2. **Why it matters**: the defender's view and the attacker's view.
3. **Essential commands**: a table of 5 to 15 commands. Master these; everything else is learned on demand.
4. **Demonstration**: a worked example with the real command **and the output you should see**.
5. **Hands-on practice**: exact steps on a safe target.
6. **Verification**: a checklist that proves it worked.
7. **Check yourself**: 3 to 5 questions, answers at the bottom.
8. **Ethics and safety note**: what could go wrong, and what is allowed.
9. **Documentation**: what to save and the commit message to use.

Also include **Troubleshooting** (common errors and fixes) and **Further reading**.

## Writing rules

- **One idea per section.** If it needs two, split the lesson.
- **Explain every command.** Never paste a command without saying what it does and what its important flags mean.
- **Show expected output**, trimmed to what matters. Use text, not screenshots (screenshots are ignored by git and cannot be searched).
- **Say what failure looks like**, and what to do about it.
- **Define a term the first time you use it** and add it to `GLOSSARY.md`.
- **Use real, safe targets** in examples: `localhost`, your own VM, `scanme.nmap.org` (where its policy permits), OWASP Juice Shop. Never use a real organization's name in an attack example.
- **No secrets, no real tokens, no real personal data**, even in examples. Use `REDACTED`.

## Commands and code

- Put commands in fenced blocks with a language tag (`bash`, `python`).
- Put a `$` only in transcripts that show output; leave it off when the reader should copy and paste.
- Comment non-obvious lines.
- Scripts: start with `#!/usr/bin/env bash`, a one-paragraph purpose comment, and `--help`. Make them safe to re-run. Print what they do.
- Anything destructive (deleting, formatting, overwriting) must ask first or default to a dry run.

## Files and naming

| Thing | Convention | Example |
|-------|-----------|---------|
| Folders and files | `NN-kebab-case`, numbered in learning order | `03-files-and-filesystems/` |
| Lessons | `NN-topic.md` | `02-permissions.md` |
| Writeups | `NN-short-title.md` in `14-documentation/writeups/` | `03-sql-injection-juice-shop.md` |
| Scripts | `verb-noun.sh` | `new-target.sh` |
| Templates | Plain lowercase in `12-templates/` | `bug-report.md` |

Do not leave `.bak` files, timestamped copies, or compiled binaries in git. Use git history instead of backups.

## Front matter

Every lesson begins with this block so tools can read it:

```yaml
---
title: Mounting Filesystems
status: draft          # draft | reviewed | complete
level: beginner        # beginner | intermediate | advanced
time: 45 min
created: 2026-11-22
prerequisites: [03-files-and-filesystems/01-fhs]
tools: [mount, lsblk]
lab-safe: yes          # yes = only touches your own machine or lab
---
```

## Commits

Small and descriptive, present tense, with the module in the prefix:

```
rhcsa: add module 03 part 02 (links and inodes)
bugbounty: add recon checklist for authenticated testing
docs: fix broken path in setup guide
```

## Review checklist (before you mark a lesson `complete`)

- [ ] Someone else (or you, after a week) can follow it cold.
- [ ] Every command was run and the output pasted is real.
- [ ] Ethics note present and accurate.
- [ ] Glossary updated.
- [ ] `./11-scripts/lab-doctor.sh` passes.
- [ ] Status mark in `CURRICULUM.md` updated.
