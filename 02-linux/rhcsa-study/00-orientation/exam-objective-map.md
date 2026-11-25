# EX200 Objective Map (RHEL 10)

The RHCSA exam (EX200) is based on **RHEL 10**. This table maps the published objectives to the modules in `rhcsa-study/`. It was built on 2026-11-25 from the objectives page at redhat.com/training/courses/ex200/examobjective. **Objectives change: re-read the live page before you book the exam and update this file.**

Status: ✅ covered by a written module · 🟡 planned module, written later · ⬜ planned but needs the topic added · ❓ not obviously in the plan yet

## Understand and use essential tools

| Objective | Module | Status |
|-----------|--------|--------|
| Access a shell prompt and issue commands with correct syntax | 01, 02 | ✅ |
| Use input-output redirection and pipes | 02 | ✅ |
| Use grep and regular expressions | 02 | ✅ |
| Access remote systems using SSH | 08 | 🟡 |
| Log in and switch users in multiuser targets | 04 | 🟡 |
| Archive, compress, unpack files (tar, gzip, bzip2) | 03 | ✅ |
| Create and edit text files | 03 | ✅ |
| Create, delete, copy, move files and directories | 03 | ✅ |
| Create hard and soft links | 03 | ✅ |
| List, set, change standard ugo/rwx permissions | 04 | 🟡 |
| Locate, read, use system documentation (man, info, /usr/share/doc) | 03 | ✅ |

## Manage software

| Objective | Module | Status |
|-----------|--------|--------|
| Configure access to RPM repositories | 06 | 🟡 |
| Install, update, remove RPM packages (dnf) | 06 | 🟡 |
| Configure Flatpak repositories and manage Flatpak packages | 06 | ⬜ add |

## Create simple shell scripts

| Objective | Module | Status |
|-----------|--------|--------|
| Conditionals, loops, arguments, command substitution | 16 | 🟡 |
| Run commands from a script and process output | 16 | 🟡 |

## Operate running systems

| Objective | Module | Status |
|-----------|--------|--------|
| Boot, reboot, shut down; boot into different targets | 05 | 🟡 |
| Interrupt the boot process to gain access (root password recovery) | 05 | ⬜ add |
| Identify CPU/memory-intensive processes, adjust priority (nice, renice), kill processes | 05 | 🟡 |
| Adjust tuned profiles | 05 | ⬜ add |
| Locate and interpret system log files and journals | 13 | 🟡 |
| Preserve system journals | 13 | ⬜ add |
| Start, stop, check status of network services (systemctl) | 05 | 🟡 |
| Securely transfer files between systems (scp, rsync) | 08 | 🟡 |

## Configure local storage

| Objective | Module | Status |
|-----------|--------|--------|
| List, create, delete partitions on GPT disks | 09 | 🟡 |
| Create and remove physical volumes, volume groups, logical volumes | 10 | 🟡 |
| Assign file systems or swap to partitions/LVs by UUID or label; persist in fstab | 09, 10 | 🟡 |
| Add new partitions, logical volumes, swap non-destructively | 09, 10 | 🟡 |

## Create and configure file systems

| Objective | Module | Status |
|-----------|--------|--------|
| Create, mount, unmount, and use VFAT, ext4, and XFS | 09 | 🟡 |
| Mount and unmount network file systems using NFS | 09 | ⬜ add |
| Configure autofs | 09 | ⬜ add |
| Extend existing logical volumes | 10 | 🟡 |
| Diagnose and correct file permission problems | 04 | 🟡 |

## Deploy, configure, and maintain systems

| Objective | Module | Status |
|-----------|--------|--------|
| Schedule tasks using at and cron; systemd timers | 14 | 🟡 |
| Start and stop services, configure them to start at boot | 05 | 🟡 |
| Configure systems to boot into a specific target automatically | 05 | 🟡 |
| Configure time service clients (chrony) | 14 | ⬜ add |
| Install and update software packages from Red Hat/Rocky repos | 06 | 🟡 |
| Work with package module streams | 06 | ❓ check live page |
| Modify the system bootloader | 05 | ⬜ add |

## Manage basic networking

| Objective | Module | Status |
|-----------|--------|--------|
| Configure IPv4 and IPv6 addresses | 07 | 🟡 |
| Configure hostname resolution | 07 | 🟡 |
| Restrict network access using firewall-cmd / firewalld | 11 | 🟡 |

## Manage users and groups

| Objective | Module | Status |
|-----------|--------|--------|
| Create, delete, modify local user accounts | 04 | 🟡 |
| Change passwords and adjust password aging | 04 | 🟡 |
| Create, delete, modify local groups and memberships | 04 | 🟡 |
| Configure privileged access (sudo) | 04 | 🟡 |

## Manage security

| Objective | Module | Status |
|-----------|--------|--------|
| Configure firewall settings (firewall-cmd) | 11 | 🟡 |
| Create and use file access control lists | 04 | ❓ check live page |
| Configure key-based authentication for SSH | 08 | 🟡 |
| Set enforcing and permissive modes for SELinux | 12 | 🟡 |
| List and identify SELinux file and process contexts | 12 | 🟡 |
| Restore default file contexts (restorecon) | 12 | 🟡 |
| Manage SELinux port labels | 12 | 🟡 |
| Use boolean settings to modify system SELinux settings | 12 | 🟡 |
| Diagnose and address routine SELinux policy violations | 12 | 🟡 |

## Containers

Containers are **not** among the published EX200 objectives for RHEL 10 as of this writing. Module 15 stays as a bonus.

## Gaps to add to the plan

The ⬜ rows above (Flatpak, interrupt boot, tuned, preserve journals, NFS, autofs, chrony, bootloader) are small topics. They will be folded into the module named in the table when that module is written, so the plan keeps its 18 modules.

## How to use this file

1. Before the exam, re-read the live objectives page and change anything that moved.
2. When you finish a module, turn its 🟡 into ✅.
3. For each ✅, you should be able to do the task **from memory, with only man pages**, inside the time you set yourself.
