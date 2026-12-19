---
title: Host Monitoring with auditd and Wazuh
status: draft
level: intermediate
time: 100 min
created: 2026-12-19
prerequisites: [07-blue-team/01-logging-fundamentals]
tools: [auditctl, ausearch, aureport, wazuh]
lab-safe: yes
---

# Host Monitoring with auditd and Wazuh

> After this lesson you can record important changes on a Linux host and explain how a central platform uses them.

## 1. Concept

**auditd** records kernel-level events that match your rules: a door sensor on chosen rooms. **Wazuh** collects events from many hosts: the control room that shows all the sensors. An **agent** runs on each host and reports to the **server**.

## 2. Why it matters

- **Defender's view:** new accounts, sudo rules, and services are small changes with large consequences.
- **Attacker's view:** staying on a system usually means changing one of these places.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `auditctl -s` / `-l` | Status / loaded rules |
| `augenrules --load` | Load `/etc/audit/rules.d/` |
| `ausearch -k KEY -i` | Find events by key, with names shown |
| `ausearch -ts today -m USER_LOGIN -i` | Today's logins |
| `aureport --summary` | Overview |
| `systemctl status wazuh-agent` | Agent state |

`-w PATH` watches a path, `-p wa` means writes and attribute changes, and `-k` adds a search key.

## 4. Demonstration

On the Rocky VM, after copying `rules/lab-audit.rules` to it:

```bash
sudo install -m 600 lab-audit.rules /etc/audit/rules.d/lab.rules
sudo augenrules --load
sudo auditctl -l
sudo useradd audittest
sudo ausearch -k identity -i | tail -20
sudo userdel -r audittest
```

In each record, `auid` is the person who first logged in, even after sudo. `uid` is the account used, `exe` is the program, and `success` is the result.

### Wazuh

An all-in-one server needs roughly 4 vCPU and 8 GB RAM, which is tight on a 14 GB host. Stop other VMs first, use a dedicated VM, and follow the current quickstart at documentation.wazuh.com. Check the installer's source before running it as root. Then:

1. Enrol the Rocky VM as an agent.
2. Turn on file integrity monitoring for `/etc`.
3. Repeat the `useradd` test and find the alert.

## 5. Hands-on practice

1. Load the rules and trigger one event for each key, using harmless changes you undo.
2. Use `ausearch` to answer: who, which program, when, and did it work?
3. Write a short table of expected events for a normal day.
4. Optional: set up Wazuh and compare what it shows with `ausearch`.

## 6. Verification

- [ ] Each key returns at least one event.
- [ ] Rules are loaded after a reboot.

## 7. Check yourself

1. Why is `auid` more useful than `uid` after sudo?
2. Why not audit every file?
3. What should happen if an agent stops reporting?

## 8. Ethics and safety note

Host monitoring can reveal personal activity. Use it on systems you run, for a stated purpose, with limited access.

## 9. Documentation

Commit with `blueteam: complete lesson 03 (host monitoring)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Rules do not load | Typo, or rules locked with `-e 2` | Read the `augenrules` output; a locked set needs a reboot |
| Too many events | Broad watch | Narrow the path |
| Agent not shown | Network or enrolment | Check the agent log and firewall |

## Further reading

- `man audit.rules`, `man ausearch`, documentation.wazuh.com

## Answers

1. It still identifies the original person.
2. It is slow, noisy, and hides what matters.
3. Raise an alert: silence may be a fault or an attack.
