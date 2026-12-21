---
title: SSH Keys, File Transfer, and Hardening
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/07-networking/lessons/part-01-nmcli-hostnames-and-troubleshooting]
tools: [ssh, ssh-keygen, ssh-copy-id, scp, rsync, sshd]
lab-safe: yes
---

# Part 01: SSH Keys, File Transfer, and Hardening

> After this lesson you can log in with a key, copy files securely, and harden the SSH server without locking yourself out.

## 1. Concept

SSH encrypts a remote session. A **key pair** is a padlock and its key: hand out copies of the padlock (public key) freely, and keep the key (private key) to yourself.

The server also has a **host key**. On the first connection you are asked to confirm its fingerprint, which is then kept in `~/.ssh/known_hosts`.

## 2. Why it matters

- **Defender's view:** keys without password logins stop password guessing.
- **Attacker's view:** an unprotected private key works anywhere its public half is installed.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `ssh USER@HOST` | Remote login |
| `ssh-keygen -t ed25519 -C "label"` | Create a key pair |
| `ssh-copy-id USER@HOST` | Install your public key |
| `ssh-add` | Load a key into the agent |
| `scp FILE USER@HOST:PATH` | Copy a file |
| `rsync -av --dry-run SRC/ USER@HOST:DST/` | Preview a sync; drop `--dry-run` to run it |
| `ssh-keygen -lf FILE` | Show a key fingerprint |
| `sudo sshd -t` | Check the server configuration |
| `sudo sshd -T` | Print the effective configuration |

In `rsync`, `SRC/` copies the contents and `SRC` copies the directory itself.

## 4. Demonstration

On the Parrot host, replacing the address with your VM's:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/rhcsa_lab -C "rhcsa lab"    # set a passphrase
ssh-copy-id -i ~/.ssh/rhcsa_lab.pub student@192.168.122.50
ssh -i ~/.ssh/rhcsa_lab student@192.168.122.50
```

On the VM, once the key login works, create `/etc/ssh/sshd_config.d/01-hardening.conf`:

```text
PermitRootLogin no
PasswordAuthentication no
MaxAuthTries 3
```

```bash
sudo sshd -t && sudo systemctl reload sshd
sudo sshd -T | grep -Ei 'permitrootlogin|passwordauthentication|maxauthtries'
```

For most options sshd uses the **first** value it reads, and drop-in files load in name order. That is why the file starts with `01-`. **Keep the current session open** and test a new login in a second terminal.

## 5. Hands-on practice

1. Create the key, install it, and log in.
2. Add a `Host rhcsa` entry to `~/.ssh/config` so `ssh rhcsa` works.
3. Copy a file with `scp`, then a directory with `rsync`, previewing first.
4. Apply the hardening and test from a second terminal.
5. Confirm password login is refused: `ssh -o PubkeyAuthentication=no student@HOST`.

## 6. Verification

- [ ] Key login works and password login is refused.
- [ ] `sshd -T` shows the three hardened values.
- [ ] `~/.ssh` is 700 and `authorized_keys` is 600.

## 7. Check yourself

1. Which half of the key pair goes on the server?
2. What might "REMOTE HOST IDENTIFICATION HAS CHANGED" mean?
3. Why run `sshd -t` before a reload?

## 8. Ethics and safety note

Never commit a private key. Use a separate key for the lab. Connect only to systems you are authorised to use.

## 9. Documentation

Commit notes only: `rhcsa: complete module 08 (ssh)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Key ignored, password requested | Loose permissions on home, `.ssh`, or the key file | Fix the modes, then read `journalctl -u sshd` |
| Key still ignored | SELinux labels | `restorecon -Rv ~/.ssh` |
| Locked out | Password login disabled too early | Use the VM console and remove the drop-in |

## Further reading

- `man ssh_config`, `man sshd_config`, `man rsync`

## Answers

1. The public key.
2. The server was rebuilt, or something is intercepting the connection. Verify the fingerprint before removing the old entry.
3. A broken configuration can stop sshd and lock you out.
