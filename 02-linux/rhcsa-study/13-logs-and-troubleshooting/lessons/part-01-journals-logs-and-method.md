---
title: Journals, Log Files, and a Troubleshooting Method
status: draft
level: beginner
time: 60 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/12-selinux/lessons/part-01-selinux]
tools: [journalctl, tail, dmesg, logger, last]
lab-safe: yes
---

# Part 01: Journals, Log Files, and a Troubleshooting Method

> After this lesson you can find why something failed from its logs, and keep the journal across reboots.

## 1. Concept

**journald** collects messages from the kernel and services into an indexed **journal**. **rsyslog** writes text files in `/var/log`. The journal is a searchable database; the text files are a diary.

| File | Holds |
|------|-------|
| `/var/log/messages` | General messages |
| `/var/log/secure` | Logins, sudo, SSH |
| `/var/log/audit/audit.log` | Audit events, SELinux denials |
| `/var/log/dnf.log` | Package activity |
| `/var/log/cron` | Scheduled jobs |

## 2. Why it matters

- **Defender's view:** logs are the evidence for every investigation.
- **Attacker's view:** intruders try to remove local logs, so send copies to another machine.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `journalctl -u UNIT -b` | One service, this boot |
| `journalctl -p err -b` | Errors and worse |
| `journalctl --since "1 hour ago"` | By time |
| `journalctl -f` | Follow live |
| `journalctl --list-boots` | Boots on record |
| `journalctl -b -1` | Previous boot |
| `journalctl -k` / `dmesg -T` | Kernel messages |
| `journalctl --disk-usage` | Space used |
| `tail -f FILE` | Follow a text log |
| `logger -t TAG "text"` | Write a test message |
| `last` / `lastb` | Successful / failed logins |

## 4. Demonstration

Keep the journal permanently:

```bash
sudo mkdir -p /etc/systemd/journald.conf.d
printf '[Journal]\nStorage=persistent\nSystemMaxUse=200M\n' | sudo tee /etc/systemd/journald.conf.d/lab.conf
sudo systemctl restart systemd-journald
sudo journalctl --flush
ls -d /var/log/journal
```

After a reboot, `journalctl --list-boots` should show more than one line.

### The method

1. **State the symptom** exactly: what, when, and for whom.
2. **Check the state:** `systemctl --failed`, `systemctl status UNIT`.
3. **Read the log** at that time: `journalctl -u UNIT --since ...`.
4. **Ask what changed:** `dnf history`, recently edited files in `/etc`.
5. **Test one idea at a time**, and undo what does not help.
6. **Confirm after a reboot**, then write it down.

Remember the usual causes: permissions, SELinux, firewall, a full disk, DNS, or a typing error.

## 5. Hands-on practice

1. Make the journal persistent, reboot, and read the previous boot's last 20 lines.
2. Send a message with `logger -t lab "hello"` and find it with `journalctl -t lab`.
3. Back up `httpd.conf`, add a wrong word, restart httpd, find the line number in the journal, and repair it.
4. Enter a wrong sudo password, then find the record in `/var/log/secure`.

## 6. Verification

- [ ] `journalctl -b -1` works after a reboot.
- [ ] I found the httpd error from the log alone.

## 7. Check yourself

1. Where is the journal kept when it is not persistent?
2. Which command shows errors from this boot only?
3. Why change one thing at a time?

## 8. Ethics and safety note

Logs contain usernames and addresses. Remove personal details before sharing them, and never commit real logs.

## 9. Documentation

Commit with `rhcsa: complete module 13 (logs)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Journal shows only your own messages | Not in a permitted group | Use `sudo`, or join `systemd-journal` |
| Times do not match | Wrong timezone or clock | `timedatectl` (module 14) |
| `/var` is filling up | Large journal | `journalctl --vacuum-size=200M` |

## Further reading

- `man journalctl`, `man journald.conf`

## Answers

1. In `/run/log/journal`, which is lost at reboot.
2. `journalctl -p err -b`.
3. Otherwise you cannot tell which change fixed, or worsened, the problem.
