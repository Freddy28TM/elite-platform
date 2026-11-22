# 11-scripts

Automation for the platform. All scripts are safe to re-run and print what they do. Run any of them with `--help` (or no arguments) to see usage.

| Script | What it does | Changes things? |
|--------|--------------|-----------------|
| `bootstrap.sh` | Creates folders and `~/` links, checks tools. With `--install`, installs missing tools from `13-configs/tools.manifest`. | Yes (only with `--install` does it install software) |
| `lab-doctor.sh` | Health check: disk space, git state, secrets and sensitive files in tracked data, targets without `SCOPE.md`, missing tools. | No |
| `new-target.sh <name> [url]` | Creates a scope-first target workspace. Asks you to confirm you will read the policy first. | Creates a folder |
| `new-lesson.sh <folder> "<Title>"` | Creates the next numbered lesson from `12-templates/lesson.md`. | Creates a file |
| `status.sh` | Regenerates `00-progress/STATUS.md` from `01-docs/CURRICULUM.md`. | Writes one file |
| `free-space.sh` | Reports what uses disk and suggests cleanup commands. | No |

## Typical use

```bash
./11-scripts/lab-doctor.sh                   # start of a session
./11-scripts/new-target.sh example.com https://example.com/security
./11-scripts/new-lesson.sh 03-networking "How Packets Travel"
./11-scripts/status.sh                       # end of a session
```

## Older scripts

`04-bug-bounty/scripts/` holds earlier recon scripts (`recon.sh`, `recon_v2.sh`, `subdomain_enum.sh`, and the lab start/stop helpers). Before using any of them on a real target, make sure the target's `SCOPE.md` allows automation and respects its rate limit.

## Writing a new script

Follow `01-docs/STYLE-GUIDE.md`: start with `#!/usr/bin/env bash`, a purpose comment, `--help`, and make it safe to re-run. Ask before anything destructive.
