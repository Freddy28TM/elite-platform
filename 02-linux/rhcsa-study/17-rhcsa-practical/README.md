# Module 17: RHCSA Practical

> Practise under exam conditions: a time limit, no notes, man pages only, and a reboot before marking.

**Where:** the Rocky VM with the two practice disks from module 09. These are original practice tasks, not real exam questions.

## Rules

1. Revert to a clean snapshot that has `/dev/vdb` and `/dev/vdc` attached and empty.
2. Set a timer for **2 hours 30 minutes**. The real exam length is shown on Red Hat's page; check it.
3. Use only `man`, `--help`, and `/usr/share/doc`.
4. Reboot, then run the checker. Work that does not survive a reboot does not count.

## Contents

| File | Purpose |
|------|---------|
| [mock-exams/mock-exam-01.md](mock-exams/mock-exam-01.md) | 16 tasks |
| [mock-exams/check-mock-01.sh](mock-exams/check-mock-01.sh) | Read-only checker for exam 01, run on the VM |
| [mock-exams/mock-exam-02.md](mock-exams/mock-exam-02.md) | 16 tasks (independent set) |
| [mock-exams/check-mock-02.sh](mock-exams/check-mock-02.sh) | Read-only checker for exam 02, run on the VM |
| [troubleshooting/break-fix.md](troubleshooting/break-fix.md) | Faults to create and repair |
| [checklists/exam-day.md](checklists/exam-day.md) | Time plan and final checks |

Take the two mock exams on **different days** (revert to a clean snapshot each
time). Aim for at least 85% on both before booking. The one-page
[command reference](../COMMAND-REFERENCE.md) is your cram sheet.
