---
title: Incident Response
status: draft
level: intermediate
time: 90 min
created: 2026-12-19
prerequisites: [07-blue-team/03-host-monitoring]
tools: [journalctl, ss, ps, sha256sum]
lab-safe: yes
---

# Incident Response

> After this lesson you can run a small incident calmly, in order, with a record that others can follow.

## 1. Concept

An **event** is anything that happens. An **incident** threatens security or breaks policy. Response works like a fire drill: the order is decided before the fire.

1. **Prepare:** contacts, access, backups, practice.
2. **Detect and analyse:** is it real, how bad, how wide?
3. **Contain:** stop it spreading.
4. **Eradicate:** remove the cause.
5. **Recover:** return to service and watch closely.
6. **Learn:** fix what allowed it.

## 2. Why it matters

- **Defender's view:** the first hour decides how much evidence survives and how far it spreads.
- **Attacker's view:** rushed responders often remove one foothold and miss another.

## 3. Essential commands

Collect what disappears first: memory and connections, then processes, then disk.

| Command | What it records |
|---------|-----------------|
| `date -u` | Time reference |
| `ss -tunap` | Connections and programs |
| `ps auxwwf` | Processes and parents |
| `who -a` / `last -Fi` | Sessions |
| `systemctl list-timers --all` | Scheduled jobs |
| `journalctl --since "-24h" -o short-iso` | Recent log |
| `sha256sum` | Proof that evidence is unchanged |

| Severity | Example | Response |
|----------|---------|----------|
| High | Active intruder, or sensitive data exposed | Now |
| Medium | One host compromised and contained | Same day |
| Low | Blocked attempt | Normal queue |

## 4. Demonstration

A collection script for a lab host. It only reads the system, and writes to a folder you choose:

```bash
#!/usr/bin/env bash
# collect-triage.sh - save volatile state. usage: sudo ./collect-triage.sh OUTPUT_DIR
set -uo pipefail
[[ $# -eq 1 ]] || { echo "usage: $0 OUTPUT_DIR" >&2; exit 2; }
umask 077
out="$1/$(hostname)-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$out" || exit 1
date -u > "$out/00-time"
ss -tunap > "$out/01-connections" 2>&1
ps auxwwf > "$out/02-processes" 2>&1
who -a > "$out/03-sessions" 2>&1
last -Fi > "$out/04-logins" 2>&1
systemctl list-timers --all --no-pager > "$out/05-timers" 2>&1
journalctl --since "-24h" -o short-iso --no-pager > "$out/06-journal" 2>&1
(cd "$out" && sha256sum 0* > SHA256SUMS)
echo "saved: $out"
```

In a real case, write to external or remote storage, not the affected disk.

### Choosing containment

| Option | Good | Risk |
|--------|------|------|
| Isolate from the network | Keeps memory | Service stops |
| Disable an account | Quick | Intruder may have another |
| Power off | Stops everything | Loses memory evidence |

## 5. Hands-on practice

Tabletop exercise: at 09:10 an alert shows a new account `svc-backup` on a web server, created at 03:12 by the web server's service account. Nobody recognises it.

1. Write your first five actions, in order.
2. Run the collection script on your VM and verify the checksums.
3. Choose a containment option and justify it.
4. Fill in `templates/incident-report.md` for this scenario.
5. List three improvements, each with an owner and a date.

## 6. Verification

- [ ] `sha256sum -c SHA256SUMS` reports OK for every file.
- [ ] My report separates known facts from suspicion.

## 7. Check yourself

1. Why not reboot first?
2. Who should decide to notify customers or regulators?
3. Why is restoring from backup alone not enough?

## 8. Ethics and safety note

Act only within your authority. Evidence is sensitive: limit access and record every transfer. Some laws set short notification deadlines, so involve legal or privacy staff early.

## 9. Documentation

Commit the exercise, not real evidence: `blueteam: complete lesson 04 (incident response)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Timeline does not line up | Mixed timezones | Convert everything to UTC |
| Program names missing in `ss` | Not run as root | Use sudo |

## Further reading

- NIST SP 800-61 (current revision), the CISA incident response playbooks

## Answers

1. It destroys memory, connections, and processes.
2. The named decision-maker, with legal or privacy advice, not the analyst alone.
3. The original weakness remains, and the backup may already be affected.
