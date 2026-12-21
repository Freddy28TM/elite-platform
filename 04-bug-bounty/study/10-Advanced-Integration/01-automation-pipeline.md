---
title: Building a Scope-Safe Recon and Triage Pipeline
status: draft
level: advanced
time: 150 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/05-Reconnaissance/02-active-recon, 04-bug-bounty/study/06-Vulnerability-Validation/01-confirming-impact]
tools: [bash, subfinder, httpx, nuclei, anew, notify]
lab-safe: yes
---

# Lesson 01: Building a Scope-Safe Recon and Triage Pipeline

> After this lesson you can chain recon tools into one scope-first pipeline that is safe to re-run, tells you only what changed, and leaves judgment to you.

## 1. Concept

Automation multiplies both your reach and your mistakes. A good pipeline is **scope-first** (refuses to run without a scope file and filters every stage to it), **idempotent** (safe to re-run; shows only new results), **throttled** (never bursts), and **advisory** (flags leads for a human, never auto-exploits). The repo's `04-bug-bounty/scripts/recon.sh` already embodies the scope-first design — this lesson extends the thinking.

## 2. Why it matters

- **Defender's view:** continuous monitoring catches new exposed assets as they appear.
- **Attacker's view:** the edge is noticing *changes* (a new subdomain, a new endpoint) fast — not re-reading the same output. But automation is exactly where out-of-scope and DoS accidents happen, so the guards matter more than the speed.

## 3. Essential building blocks

| Tool | Role |
|------|------|
| `subfinder` | Passive subdomains |
| `httpx` | Live-host probing (throttled) |
| `nuclei` | Template checks (rate-limited) |
| `anew` | Append only new lines (diffing) |
| `notify` | Send new results to you |

## 4. Demonstration

A small, scope-first wrapper. It refuses to run without a scope file, filters to it, throttles, and reports only new findings:

```bash
#!/usr/bin/env bash
# recon-watch.sh - scope-first, idempotent recon. usage: ./recon-watch.sh DOMAIN SCOPE_REGEX
set -euo pipefail
dom="${1:?domain}"; scope="${2:?in-scope suffix regex, e.g. '\.example\.com$'}"
out="recon/$dom"; mkdir -p "$out"
[[ -f "$out/scope.ok" ]] || { echo "Create $out/scope.ok after confirming policy allows this."; exit 1; }

subfinder -silent -d "$dom" \
  | grep -E "$scope" \
  | anew "$out/subs.txt" \
  | httpx -silent -rate-limit 20 \
  | anew "$out/live.txt" \
  | tee -a "$out/live-new.txt"

# Only scan NEW live hosts, gently, and never auto-exploit:
if [[ -s "$out/live-new.txt" ]]; then
  nuclei -silent -rl 20 -severity medium,high,critical -l "$out/live-new.txt" \
    | anew "$out/findings.txt"
  : > "$out/live-new.txt"
fi
echo "New this run: see $out/findings.txt (verify by hand before reporting)."
```

Every stage is filtered by `$scope`, rate-limited, and run only on *new* hosts. `findings.txt` is a to-verify list, fed into Stage 6 — never auto-submitted.

## 5. Hands-on practice

1. Read `04-bug-bounty/scripts/recon.sh` and list the guards it already has.
2. Adapt `recon-watch.sh` for a domain you own; create the `scope.ok` gate.
3. Run it twice; confirm the second run reports nothing new.
4. Add a new DNS record you control; confirm only that new host appears.
5. Write where a human must stay in the loop, and why auto-exploitation is never added.

## 6. Verification

- [ ] The pipeline refuses to run without the scope gate.
- [ ] A second identical run reports nothing new.
- [ ] Every stage is rate-limited and scope-filtered.
- [ ] Findings are advisory, verified by a human before any report.

## 7. Check yourself

1. Why must a pipeline be idempotent?
2. Where is the single most dangerous place to remove a scope filter?
3. Why should automation never auto-exploit or auto-submit?
4. What does `anew` give you that `sort -u` does not?

## 8. Ethics and safety note

Automation makes out-of-scope and denial-of-service mistakes faster and larger. Keep the scope gate and rate limits non-optional, run only against assets the program authorises, and keep a human between "lead" and "report". Continuous scanning of a target may itself need permission — check the policy.

## 9. Documentation

Keep the pipeline in `Scripts/` and its output local (git-ignored). Commit the sanitised script and notes:

```bash
git add -A && git commit -m "bugbounty: complete C.10 lesson 01 (automation pipeline)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Re-runs re-report everything | `anew` targets missing/wrong | Point `anew` at persistent files |
| Pipeline touches out-of-scope host | Weak regex | Anchor the suffix (`\.example\.com$`) |
| Scans too aggressively | No rate flags | Add `-rate-limit`/`-rl` to every stage |

## Further reading

- The ProjectDiscovery tool docs (subfinder, httpx, nuclei, notify, anew); `04-bug-bounty/scripts/recon.sh`

## Answers

1. So it can run continuously without re-processing old results or re-alerting on known findings.
2. The subdomain/host filter — removing it lets later active stages hit out-of-scope assets.
3. Automated exploitation causes uncontrolled, possibly harmful actions and removes human judgment and accountability.
4. `anew` appends only lines not already in the file and prints just those, giving a live diff across runs.
