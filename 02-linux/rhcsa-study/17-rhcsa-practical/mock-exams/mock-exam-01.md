# Mock Exam 01

Time: 2 hours 30 minutes. All settings must survive a reboot. SELinux must stay enforcing and firewalld must stay running.

1. Set the hostname to `exam.lab.local`.
2. Create group `analysts` (GID 6000). Create `maya` (UID 3001) and `omar` (UID 3002) with `analysts` as a supplementary group, and `batch` with no login shell.
3. Set `maya`'s maximum password age to 45 days.
4. Let members of `analysts` run every command with sudo.
5. Create `/srv/analysts`, owned by group `analysts`. Members have full access, others have none, and new files inherit the group.
6. Give `omar` read-only access to `/srv/report.txt` with an ACL. The file is owned by root with mode 600 before the ACL.
7. On `/dev/vdb`, create a 500 MiB XFS partition mounted by UUID at `/mnt/exam`.
8. On `/dev/vdc`, create volume group `vgexam` with 16 MiB extents, and logical volume `lvexam` of 40 extents, formatted ext4 and mounted at `/mnt/lvexam`.
9. Add 256 MiB of swap on unused space, without disturbing existing swap.
10. Serve `/var/www/html/index.html`, containing `exam ready`, with httpd on port **8282**, reachable from outside.
11. As `maya`, run `logger -t exam heartbeat` every 15 minutes with cron.
12. Make the system journal persistent.
13. Configure chrony to use `pool.ntp.org`.
14. Create `/usr/local/bin/count.sh`: given a directory, print the number of regular files directly inside it. With no argument, exit 2.
15. Find every file under `/etc` larger than 100 KiB and save the list to `/root/bigfiles.txt`.
16. Create `/root/etc.tar.bz2`, a bzip2 archive of `/etc/ssh`.

Reboot, then run `sudo ./check-mock-01.sh`.

## If you lose marks

| Task | Module | Task | Module |
|------|--------|------|--------|
| 1 | 07 | 10 | 05, 11, 12 |
| 2 to 6 | 04 | 11, 13 | 14 |
| 7 | 09 | 12 | 13 |
| 8, 9 | 10 | 14 | 16 |
| 15 | 02 | 16 | 03 |
