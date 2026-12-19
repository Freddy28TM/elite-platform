---
title: Users, Groups, Password Aging, and sudo
status: draft
level: beginner
time: 90 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-08-final-review]
tools: [useradd, usermod, userdel, groupadd, passwd, chage, visudo]
lab-safe: yes
---

# Part 01: Users, Groups, Password Aging, and sudo

> After this lesson you can create, change, lock, and delete accounts, control password expiry, and grant administrator rights without sharing the root password.

## 1. Concept

A **user** is a number (UID) with a name attached. A **group** is a number (GID) that collects users. Think of a building: the UID is your badge, groups are the departments printed on it, and permissions are the door rules.

| File | Holds |
|------|-------|
| `/etc/passwd` | Name, UID, primary GID, home, shell (world-readable) |
| `/etc/shadow` | Password hashes and aging (root only) |
| `/etc/group` | Groups and their supplementary members |
| `/etc/login.defs` | Defaults for new accounts |
| `/etc/skel/` | Files copied into each new home directory |
| `/etc/sudoers`, `/etc/sudoers.d/` | Who may run what as whom |

Every user has one **primary** group (owns the files they create) and any number of **supplementary** groups.

## 2. Why it matters

- **Defender's view:** stale accounts and broad sudo rules are among the most common audit findings.
- **Attacker's view:** a forgotten account with a weak password is a way in, and a loose sudo rule is a way up.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `useradd -u UID -G GROUP -s SHELL NAME` | Create a user |
| `passwd NAME` | Set a password |
| `usermod -aG GROUP NAME` | **Add** a supplementary group |
| `usermod -L NAME` / `-U` | Lock / unlock the password |
| `userdel -r NAME` | Delete a user and their home |
| `groupadd -g GID NAME` | Create a group |
| `chage -l NAME` | Show password aging |
| `chage -M 90 -W 7 NAME` | Expire after 90 days, warn 7 days before |
| `id NAME` | Show UID, GID, and groups |
| `su - NAME` | Switch user with a full login environment |
| `visudo -f FILE` | Edit a sudoers file with a syntax check |

`-a` in `usermod -aG` means append. **Without it, `-G` replaces every supplementary group**, which can remove someone from `wheel`.

## 4. Demonstration

Run on the Rocky VM. *Illustrative output; your dates will differ.*

```text
$ sudo groupadd -g 5000 devs
$ sudo useradd -u 2001 -G devs -c "Alice Lab" alice
$ id alice
uid=2001(alice) gid=2001(alice) groups=2001(alice),5000(devs)
$ sudo chage -M 90 -W 7 alice
$ sudo chage -l alice | grep -E 'Maximum|warning'
Maximum number of days between password change          : 90
Number of days of warning before password expires       : 7
```

A sudo rule in its own file:

```bash
echo '%devs ALL=(root) /usr/bin/systemctl restart chronyd' | sudo tee /etc/sudoers.d/devs
sudo chmod 440 /etc/sudoers.d/devs
sudo visudo -c                # checks every sudoers file
sudo -l -U alice              # shows what alice may run
```

Read the rule as: members of group `devs`, on any host, may run this one command as root.

## 5. Hands-on practice

Target: the Rocky VM, after taking a snapshot.

1. Create group `ops` with GID 5100.
2. Create `bob` (UID 2002, supplementary group `ops`) and `svcapp`, a service account that cannot log in (`-s /sbin/nologin`).
3. Give `bob` a lab password, and force a change at next login: `sudo chage -d 0 bob`.
4. Set new-account defaults: `PASS_MAX_DAYS 60` in `/etc/login.defs`. Create `carol` and confirm with `chage -l`. Note that `bob` did not change.
5. Let `ops` run all commands through sudo, using `/etc/sudoers.d/ops`.
6. Lock `carol`, and find the `!` in her `/etc/shadow` entry.

## 6. Verification

- [ ] `id bob` shows UID 2002 and group `ops`.
- [ ] `getent passwd svcapp` ends in `/sbin/nologin`.
- [ ] `sudo visudo -c` reports every file parsed OK.
- [ ] `sudo -l -U bob` lists the `ops` rule.

## 7. Check yourself

1. What goes wrong with `usermod -G wheel bob`?
2. Does editing `/etc/login.defs` change existing users?
3. Why use `visudo` rather than a plain editor?
4. Does `usermod -L` stop a login that uses an SSH key?

## 8. Ethics and safety note

Practise only on the VM. Keep one root shell open while changing sudo rules, so a mistake cannot lock you out. Never copy real password hashes into notes or git.

## 9. Documentation

Save your commands in `notes/lesson-notes.md`, then commit with `rhcsa: complete module 04 part 01 (users and sudo)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| New group does not appear in `id` | Groups are read at login | Log out and back in, or `newgrp GROUP` |
| `userdel: user bob is currently used by process` | Still logged in | End the session, then retry |
| sudo stopped working for everyone | Syntax error | Fix it from the open root shell with `visudo` |

## Further reading

- `man useradd`, `man chage`, `man 5 sudoers`

## Answers

1. It replaces all supplementary groups with only `wheel`. Use `-aG`.
2. No. It only applies to accounts created afterwards. Use `chage` for existing ones.
3. It locks the file and refuses to install a broken configuration.
4. Not necessarily. It only locks the password. Expire the account too: `usermod -L -e 1 NAME`.
