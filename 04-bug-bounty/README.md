# 04-bug-bounty

Web and API security testing: a course, a workflow, and the workspace for real targets.

> Read `01-docs/ETHICS-AND-LEGAL.md` first. No real target gets touched until its `SCOPE.md` is complete.

## The workflow (one layout, always the same)

| Step | What you do | Where |
|------|-------------|-------|
| 1. Choose | Pick a program. Read its **official policy** end to end. | the program's page |
| 2. Scope | Create the workspace and fill `SCOPE.md`: assets, rules, automation and AI-tool rules, rate limit, headers. Decide go or no-go. | `./11-scripts/new-target.sh <name> <url>` |
| 3. Preflight | Tick `12-templates/engagement-checklist.md`. | `12-templates/` |
| 4. Recon | Passive first, then active only if the policy allows it. Save output in the target's `recon/`. | `targets/01-active/<name>/recon/` |
| 5. Test manually | Use Burp and your own reasoning. Focus on logic and access control, where scanners are weak. | `notes/` |
| 6. Validate | Prove impact with the smallest safe action. | `findings/` |
| 7. Report | One finding per file, written with `12-templates/bug-report.md`. Submit through the official channel only. | `findings/` |
| 8. Review | Record lessons in the weekly review. Move the target to `02-old/` when finished. | `00-progress/weekly/` |

## Folder layout

```
04-bug-bounty/
├── README.md             this file
├── study/                the course (modules 00 to 10)
├── notes/                checklists: recon, vulnerability, how to organize targets
├── scripts/              older recon and lab helper scripts
├── targets/
│   ├── 01-active/<name>/ one folder per live target
│   │   ├── SCOPE.md      required before any testing
│   │   ├── recon/        local only (ignored by git)
│   │   ├── scans/        local only
│   │   ├── evidence/     local only
│   │   ├── findings/     F-001-short-title.md, one file per finding
│   │   └── notes/
│   ├── 02-old/           finished targets
│   └── 03-crypto-wallet/ specialized targets
└── templates/            (use 12-templates/ at the repo root)
```

Everything under `01-active/<name>/` and `02-old/<name>/` is **ignored by git**, because it comes from real targets. This is on purpose.

## Where the course is

`study/` holds modules 00 to 10 (see `01-docs/CURRICULUM.md`, Track C). Start with `study/00-Project-Foundation/00-rules-of-engagement.md`.

## Practice before real programs

Run Juice Shop locally and practice every technique there first:

```bash
podman run --rm -p 127.0.0.1:3000:3000 docker.io/bkimminich/juice-shop
# then open http://127.0.0.1:3000
```

Binding to `127.0.0.1` keeps the vulnerable app off your network.

## Automation and AI

Some programs forbid automated tools or AI agents. Check `SCOPE.md` first. When a program forbids them, test manually, and do not use AI tools to run or direct the testing.

## Cleaning up legacy layout

Earlier versions kept per-target data in `recon/<domain>/` at this level and had separate `findings/`, `evidence/`, and `scans/` folders. New work goes in `targets/01-active/<name>/`. Move old data in when convenient:

```bash
mkdir -p targets/01-active/gitlab.com/recon && mv recon/gitlab.com/* targets/01-active/gitlab.com/recon/
```

Then create a `SCOPE.md` for it with `12-templates/target-scope.md`. Targets without one show as a `[FAIL]` in `lab-doctor.sh`.
