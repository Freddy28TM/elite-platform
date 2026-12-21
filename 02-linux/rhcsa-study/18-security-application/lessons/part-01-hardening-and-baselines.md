---
title: Applying It - Hardening and Baselines
status: draft
level: intermediate
time: 120 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/13-logs-and-troubleshooting/lessons/part-01-journals-logs-and-method]
tools: [oscap, auditctl, ss, rpm, systemd-analyze]
lab-safe: yes
---

# Part 01: Hardening and Baselines

> After this lesson you can measure a server's security, improve it without breaking it, and detect later changes.

## 1. Concept

**Hardening** means removing what is not needed and tightening what remains. A **baseline** is a record of the known good state, like photos of a rental flat on the day you move in. Without one you cannot show what changed.

## 2. Why it matters

- **Defender's view:** most improvements are simple: patch, reduce, restrict, record.
- **Attacker's view:** unpatched software, spare services, and excess rights are the usual openings.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `dnf updateinfo list security` | Outstanding security updates, where the repository publishes them |
| `ss -tulnp` | Listening services |
| `systemctl list-unit-files --state=enabled` | What starts at boot |
| `awk -F: '$3==0' /etc/passwd` | Accounts with UID 0 |
| `rpm -Va` | Files that differ from their packages |
| `systemd-analyze security UNIT` | Sandbox rating of a service |
| `auditctl -l` / `augenrules --load` | List / load audit rules |
| `oscap xccdf eval ...` | Scan against a security profile |

## 4. Demonstration

Record a baseline and compare it later:

```bash
mkdir -p ~/baseline/before && cd ~/baseline/before
ss -tulnH | awk '{print $1,$5}' | sort > ports
systemctl list-unit-files --state=enabled --no-legend | sort > units
getent passwd | sort > users
rpm -qa | sort > packages
sudo find / -xdev -perm /6000 -type f | sort > setid
```

After changes, repeat into `~/baseline/after` and run `diff -r ~/baseline/before ~/baseline/after`.

Scan with OpenSCAP:

```bash
sudo dnf install -y openscap-scanner scap-security-guide
ls /usr/share/xml/scap/ssg/content/
oscap info /usr/share/xml/scap/ssg/content/ssg-FILE-ds.xml
sudo oscap xccdf eval --profile PROFILE_ID --report ~/scan.html \
  /usr/share/xml/scap/ssg/content/ssg-FILE-ds.xml
```

Take `ssg-FILE-ds.xml` and `PROFILE_ID` from the first two outputs. Read each finding before changing anything: some will not suit your server.

Watch important files with audit rules:

```bash
printf '%s\n' '-w /etc/passwd -p wa -k identity' '-w /etc/sudoers.d/ -p wa -k sudoers' \
  | sudo tee /etc/audit/rules.d/lab.rules
sudo augenrules --load
sudo ausearch -k identity -i | tail
```

## 5. Hands-on practice

1. Record a baseline and run an OpenSCAP scan.
2. Choose five failures. For each, write the risk, the change, and how to undo it.
3. Apply them one at a time, testing SSH and the web server after each.
4. Scan again and compare.
5. Add a user, then find the event with `ausearch -k identity`.

## 6. Verification

- [ ] The second scan shows my five items passing.
- [ ] Services still work after a reboot.
- [ ] I can explain every line in the baseline `diff`.

## 7. Check yourself

1. Why record a baseline before hardening?
2. Is a 100% scan score the goal?
3. What does `c` in `rpm -Va` output tell you?

## 8. Ethics and safety note

Scan and change only systems you administer. Reports list weaknesses, so keep them out of the public repository.

## 9. Documentation

Write a one-page case study in `case-studies/`: before, changes, after, remaining risk. Commit with `rhcsa: complete module 18 (security application)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Locked out after hardening | SSH or account rule | Use the console, or revert the snapshot |
| No audit events | Rules not loaded | `auditctl -l`, then `augenrules --load` |

## Further reading

- `man oscap`, `man audit.rules`, CIS Benchmarks (cisecurity.org)

## Answers

1. So you can prove what changed, and undo it.
2. No. The goal is acceptable risk for a working service, with exceptions recorded.
3. The file is a configuration file, where changes are often expected.
