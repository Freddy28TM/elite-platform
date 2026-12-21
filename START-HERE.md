# START HERE

Welcome to the **Elite Cybersecurity Platform**. It is three things at once:

| It is a... | Which means |
|------------|-------------|
| **Class** | A step-by-step curriculum from Linux basics to offensive and defensive security. Every lesson says what to do, what you should see, and how to check yourself. |
| **Workstation** | A working lab: tools, scripts, and a repeatable workflow for authorized testing. |
| **Reference** | Everything you do gets written down, so you (or anyone you hand this to) can repeat it later. |

You do not need to be an expert. You do need to follow the steps in order and respect one rule.

## The one rule

> **Only test systems you own, or systems that have given you clear written permission.**

Real targets (bug bounty programs) are allowed only after you have read the program's policy and recorded it in a `SCOPE.md` file. Read `01-docs/ETHICS-AND-LEGAL.md` before anything else. It takes 15 minutes and protects you.

## Your first 30 minutes

```bash
# 1. Get the project
git clone https://github.com/Freddy28TM/elite-platform.git
cd elite-platform

# 2. Set up folders and check which tools you already have (changes nothing important)
./11-scripts/bootstrap.sh

# 3. Install missing tools (asks for your sudo password)
./11-scripts/bootstrap.sh --install

# 4. Health check: disk space, tools, repo safety
./11-scripts/lab-doctor.sh

# 5. Read the rules, then do the first lesson
less 01-docs/ETHICS-AND-LEGAL.md
less 04-bug-bounty/study/00-Project-Foundation/00-rules-of-engagement.md
```

If step 4 prints `[FAIL]` lines, fix those first. Each line says what to do.

## Pick your path

- **Total beginner:** follow `01-docs/CURRICULUM.md` from Track A (Linux) downward. Do not skip ahead.
- **Already know Linux:** start at Track B (networking), then Track C (web and bug bounty) or Track D (reverse engineering).
- **Defender:** do Tracks A and B, then jump to Track F (blue team) and Track G (GRC).
- **Instructor handing this to a student:** read `01-docs/HANDOFF.md`.

## Daily workflow (workstation mode)

```bash
./11-scripts/lab-doctor.sh                         # 1. Is the lab healthy?
./11-scripts/new-target.sh example.com <policy-url>   # 2. New target (asks you to read the policy first)
./11-scripts/new-lesson.sh 02-linux/rhcsa-study/03-files-and-filesystems/lessons "Mounting Filesystems"
./11-scripts/status.sh                             # 3. Refresh 00-progress/STATUS.md
git add -A && git commit -m "describe what you learned or built"
```

## Map of the repository

| Folder | What lives here |
|--------|-----------------|
| `00-progress/` | `STATUS.md` (auto-generated) and weekly reviews |
| `01-docs/` | Ethics, curriculum, style guide, glossary, handoff guide, roadmaps |
| `02-linux/` | Linux fundamentals and the RHCSA course |
| `03-networking/` | Networking fundamentals |
| `04-bug-bounty/` | Web and API testing course, targets, scripts |
| `05-reverse-engineering/` | Binary analysis and exploit development |
| `06-red-team/` | Offensive operations course |
| `07-blue-team/` | Detection, incident response, forensics (draft lessons) |
| `08-grc/` | Governance, risk, compliance (draft lessons) |
| `09-infrastructure/` | Lab network and vulnerable practice targets |
| `10-tools/` | Notes on third-party tools (the tools themselves are not in git) |
| `11-scripts/` | Automation: bootstrap, doctor, new-target, new-lesson, status |
| `12-templates/` | Lesson, scope, report, and checklist templates |
| `13-configs/` | Tool manifest and configuration |
| `14-documentation/` | Writeups |
| `15-logs/` | Activity logs (local only) |

## Stuck?

1. Re-read the lesson's **Troubleshooting** section.
2. Run `./11-scripts/lab-doctor.sh`.
3. Look the term up in `01-docs/GLOSSARY.md`.
4. Write down exactly what you ran and what you saw. A good question is half the answer.
