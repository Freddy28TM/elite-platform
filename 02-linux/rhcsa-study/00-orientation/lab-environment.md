# Lab Environment

| Modules | System | Extra needs |
|---------|--------|-------------|
| 01 to 03, 16 | Parrot or any Linux | None |
| 04 to 08, 11 to 15, 18 | Rocky Linux 10 VM | Snapshot first |
| 09, 10, 17 | Rocky Linux 10 VM | Two empty 2 GB disks (module 09, part 01) |

Rules:

1. Snapshot before storage, boot, SELinux, and SSH changes.
2. Keep the VM on libvirt's NAT network, and use lab-only passwords.
3. Reboot after each lab. If it does not survive, it is not finished.
4. Run `hostname` before a destructive command, to be sure you are on the VM.
