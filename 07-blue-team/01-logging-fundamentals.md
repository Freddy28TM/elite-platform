---
title: Logging Fundamentals
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/13-logs-and-troubleshooting/lessons/part-01-journals-logs-and-method]
tools: [journalctl, awk, rsyslog]
lab-safe: yes
---

# Logging Fundamentals

> After this lesson you can decide what to log, find it, summarise it, and protect it.

## 1. Concept

A log entry should answer: **who** did **what**, **where**, **when**, and **did it work?** Logging is a building's visitor book. It only helps if people sign it, the clock is right, and nobody can tear out pages.

## 2. Why it matters

- **Defender's view:** you cannot detect or investigate what was never recorded.
- **Attacker's view:** local logs can be altered after a break-in, so a separate copy matters.

## 3. Essential commands

| Source | Where | Answers |
|--------|-------|---------|
| Logins, sudo | `journalctl -u ssh` (`sshd` on RHEL), `/var/log/auth.log` or `/var/log/secure` | Who logged in? |
| Web server | `/var/log/nginx/access.log`, `/var/log/httpd/access_log` | What was requested? |
| Audit | `/var/log/audit/audit.log` | Which file or command? |
| Packages | `/var/log/dpkg.log`, `/var/log/dnf.log` | What was installed? |
| DNS, firewall | Resolver and firewall logs | What was contacted? |

| Command | What it does |
|---------|--------------|
| `journalctl --since today -o json` | Structured output |
| `awk '{print $1}' FILE \| sort \| uniq -c \| sort -rn` | Count by first field |
| `timedatectl` | Check the clock |

## 4. Demonstration

Create sample data using documentation addresses:

```bash
mkdir -p ~/bluelab && cd ~/bluelab
cat > access.log <<'LOG'
192.0.2.10 - - [19/Dec/2026:10:00:01 +0000] "GET / HTTP/1.1" 200 512
192.0.2.10 - - [19/Dec/2026:10:00:04 +0000] "GET /about HTTP/1.1" 200 734
198.51.100.7 - - [19/Dec/2026:10:01:00 +0000] "GET /admin HTTP/1.1" 404 153
198.51.100.7 - - [19/Dec/2026:10:01:01 +0000] "GET /backup.zip HTTP/1.1" 404 153
198.51.100.7 - - [19/Dec/2026:10:01:02 +0000] "GET /.env HTTP/1.1" 404 153
LOG
awk '$9==404 {print $1}' access.log | sort | uniq -c | sort -rn
```

```text
      3 198.51.100.7
```

One address requested three missing, sensitive-looking files in two seconds. That is a lead, not proof of harm: all three failed.

### A logging plan

| Decision | Starting point |
|----------|----------------|
| What | Logins, privilege use, configuration changes, web and DNS requests |
| Never log | Passwords, tokens, full card numbers |
| Time | UTC, synchronised with NTP |
| Where | Local, plus a separate log server |
| How long | Set by law, contract, and need; write it down |
| Who can read | Named roles only |

## 5. Hands-on practice

1. Run the demonstration, then list the paths each address requested.
2. Fail an SSH login to your own VM, find the record, and identify who, what, where, when, and the result.
3. Write a logging plan for your lab.

## 6. Verification

- [ ] I found my failed login and its source address.
- [ ] My plan names an owner and a retention time.

## 7. Check yourself

1. Why log successes as well as failures?
2. Why use UTC?
3. Why send logs to another machine?

## 8. Ethics and safety note

Logs contain personal data. Collect what you need, limit access, and delete on schedule.

## 9. Documentation

Commit with `blueteam: complete lesson 01 (logging)`. Real logs stay out of git.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Log file does not exist | Journal only, or another distribution | Use `journalctl` |
| Field numbers are wrong | Different log format | Check one line first |

## Further reading

- NIST SP 800-92, the OWASP Logging Cheat Sheet

## Answers

1. A success after many failures may be the most important event.
2. Events from different machines line up without conversion.
3. An intruder on the first machine cannot easily change the copy.
