# Handoff Guide

How to give this project to someone else so they can learn from it and run it without you.

## What the recipient needs

| Item | Minimum | Recommended |
|------|---------|-------------|
| OS | Debian 13, Parrot, or Kali (a VM is fine) | Parrot Security 7.x |
| RAM | 8 GB | 16 GB |
| Disk | 100 GB free | 400 GB+ |
| Internet | Needed for installs | Stable connection |
| Time | 5 to 8 hours a week | A fixed weekly slot |
| Skills | Can use a keyboard and follow instructions | None else |

## Steps for the recipient

```bash
git clone https://github.com/Freddy28TM/elite-platform.git
cd elite-platform
./11-scripts/bootstrap.sh --install     # folders, links, tools
./11-scripts/lab-doctor.sh              # everything should be OK or WARN
less START-HERE.md
less 01-docs/ETHICS-AND-LEGAL.md        # mandatory
```

Then follow `01-docs/CURRICULUM.md` in order.

## What is public and what is private

This repository is public and contains **teaching material only**. Real-target data never goes in it.

| Public (in git) | Private (stays on your machine) |
|-----------------|--------------------------------|
| Lessons, templates, scripts, writeups of practice targets | Recon output, scans, HAR files, screenshots, evidence |
| Scope notes for public programs | Draft or open findings and reports |
| Tool manifest and configs without secrets | API keys, tokens, `.env`, wordlist copies, VM images |

If you want to share real work with a mentor, do it privately (an encrypted archive or a private repository), not in this repo.

## Before you hand it out (checklist)

- [ ] `./11-scripts/lab-doctor.sh` shows no `[FAIL]`.
- [ ] `git status` is clean and everything is pushed.
- [ ] No secrets: `git grep -nI -iE 'password|token|secret|api[_-]?key'` shows only prose.
- [ ] README and START-HERE match the real structure.
- [ ] `./11-scripts/status.sh` has been run so `00-progress/STATUS.md` is current.
- [ ] Every lesson marked `complete` has been followed cold by someone else (or by you after a break).
- [ ] The license is correct (MIT for original material; third-party tools keep their own licenses).

## Teaching with it (for instructors)

- **Pace:** one module a week for Track A, then two weeks per module for Tracks C to E.
- **Weekly rhythm:** lesson, lab, self-check, then a `weekly-review.md` entry (template in `12-templates/`).
- **Assessment:** the self-check questions, the lab verification checklists, and a final capstone (one documented engagement against a practice target, with a report in `12-templates/bug-report.md` format).
- **Ethics first:** do not let anyone touch a real program until they have completed lesson `00-rules-of-engagement` and produced a correct `SCOPE.md` for a public program.
- **Hold the line on authorization.** A student who tests something without permission should stop and repeat the ethics module.

## Updating the project

- Add lessons with `./11-scripts/new-lesson.sh`.
- Add tools to `13-configs/tools.manifest` so they install the same way for everyone.
- Update the status marks in `CURRICULUM.md`, then run `status.sh`.
- Make small commits with clear messages (see `STYLE-GUIDE.md`).
