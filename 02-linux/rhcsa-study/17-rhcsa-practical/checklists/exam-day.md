# Exam-Day Checklist

**Before:** read Red Hat's current objectives, identification rules, and system check for remote exams. Follow the exam agreement and never share exam content.

**First 10 minutes**
- [ ] Read every task. Mark the easy ones and those that others depend on.
- [ ] Confirm network, repositories, and root access first.

**While working**
- [ ] Make every change persistent: `enable`, `--permanent`, `fstab`, `setsebool -P`.
- [ ] Copy names, sizes, and paths exactly.
- [ ] Run `findmnt --verify` and `mount -a` before any reboot.
- [ ] Stuck for 10 minutes? Note it and move on.

**Last 25 minutes**
- [ ] Reboot everything.
- [ ] Check `systemctl --failed`, `df -h`, `swapon --show`, `getenforce`, `firewall-cmd --list-all`.
- [ ] Re-read each task against the live system.
