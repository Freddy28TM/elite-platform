---
title: Services, Targets, Bootloader, and Root Recovery
status: draft
level: intermediate
time: 100 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/05-processes-and-services/lessons/part-01-processes-priority-and-tuned]
tools: [systemctl, journalctl, grubby, grub2-mkconfig]
lab-safe: yes
---

# Part 02: Services, Targets, Bootloader, and Root Recovery

> After this lesson you can manage services, choose the boot target, change kernel arguments, and recover a lost root password on your own VM.

## 1. Concept

**systemd** is the first process (PID 1). It manages **units**: services, mounts, timers, and **targets**, which are named groups of units such as `multi-user.target`.

Two separate questions: is it running **now** (start/stop), and will it run **at boot** (enable/disable)? The exam grades after a reboot, so both matter.

Boot order: firmware, GRUB, kernel and initramfs, systemd, default target.

## 2. Why it matters

- **Defender's view:** each unneeded service is extra attack surface. Physical or console access allows root recovery, so protect consoles and encrypt disks.
- **Attacker's view:** a new unit file is a common way to survive a reboot.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `systemctl status UNIT` | State and recent log lines |
| `systemctl enable --now UNIT` | Start now and at every boot |
| `systemctl disable --now UNIT` | Stop now and at boot |
| `systemctl reload UNIT` | Re-read configuration without stopping |
| `systemctl mask UNIT` | Prevent any start |
| `systemctl --failed` | List failed units |
| `systemctl edit UNIT` | Create an override safely |
| `systemctl get-default` / `set-default TARGET` | Default boot target |
| `systemctl isolate TARGET` | Change target now |
| `grubby --info=ALL` | Show kernel entries and arguments |
| `grubby --update-kernel=ALL --args="X"` | Add a kernel argument (`--remove-args` removes it) |

## 4. Demonstration

*Illustrative output.*

```text
$ sudo systemctl enable --now chronyd
$ systemctl is-active chronyd; systemctl is-enabled chronyd
active
enabled
$ systemctl get-default
multi-user.target
$ sudo grubby --update-kernel=ALL --remove-args="quiet"
$ sudo grubby --info=DEFAULT | grep args
```

To change the GRUB menu timeout, set `GRUB_TIMEOUT` in `/etc/default/grub`, then:

```bash
sudo grub2-mkconfig -o /boot/grub2/grub.cfg
```

### Recovering the root password

Use the VM console, not SSH.

1. Reboot. At the GRUB menu, highlight the entry and press `e`.
2. Add `rd.break` to the end of the line beginning `linux`. Press `Ctrl+x`.
3. At the recovery prompt:

```bash
mount -o remount,rw /sysroot
chroot /sysroot
passwd root
touch /.autorelabel
exit
exit
```

`/.autorelabel` makes SELinux repair file labels at the next boot. Skipping it can leave `/etc/shadow` mislabelled and block every login. The relabel takes several minutes; do not interrupt it.

If your release asks for the root password at `rd.break`, use `init=/bin/bash` instead: `mount -o remount,rw /`, `passwd root`, `touch /.autorelabel`, then `exec /usr/lib/systemd/systemd`.

## 5. Hands-on practice

1. Snapshot the VM as `before-boot`.
2. Install `httpd`, enable and start it, reboot, and confirm it is running.
3. Mask `httpd`, try to start it, read the error, then unmask it.
4. Set the default target to `multi-user.target`.
5. Recover the root password. Aim for under 10 minutes including the relabel.

## 6. Verification

- [ ] `systemctl is-enabled httpd` prints `enabled` after a reboot.
- [ ] I can log in with the new root password.
- [ ] `getenforce` still prints `Enforcing`.

## 7. Check yourself

1. What is the difference between `start` and `enable`?
2. What does `mask` do that `disable` does not?
3. Why create `/.autorelabel`?

## 8. Ethics and safety note

Root recovery gives full control of a machine. Use it only on systems you own or administer. Snapshot before changing boot settings.

## 9. Documentation

Commit with `rhcsa: complete module 05 part 02 (services and boot)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Edited unit file is ignored | Not reloaded | `systemctl daemon-reload`, then restart |
| `Authentication token manipulation error` | `/sysroot` is read-only | Remount it read-write |
| VM does not boot | Bad kernel argument | Press `e` in GRUB, correct it, then fix it with `grubby` |

## Further reading

- `man systemctl`, `man 7 bootup`, `man grubby`

## Answers

1. `start` acts now only; `enable` acts at boot only. `enable --now` does both.
2. It links the unit to `/dev/null`, so nothing can start it, even as a dependency.
3. So SELinux relabels files changed while its policy was not loaded.
