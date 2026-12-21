# Mock Exam 02

Time: 2 hours 30 minutes. All settings must survive a reboot. SELinux must stay enforcing and firewalld must stay running. These are original practice tasks, not real exam questions.

> Take this on a **different day** from Mock Exam 01, on a clean snapshot with empty `/dev/vdb` and `/dev/vdc` attached. Aim for 85% or more on both.

1. Set the hostname to `server2.exam.lab`.
2. Create group `devs` (GID 5500). Create `lena` (UID 4101) and `raj` (UID 4102) with `devs` as a supplementary group, and `svc` with no login shell.
3. Set `raj`'s maximum password age to 30 days.
4. Let members of `devs` run every command with sudo.
5. Create `/srv/devs`, owned by group `devs`. Members have full access, others have none, and new files inherit the group.
6. Give `lena` read-write access to `/srv/data.txt` with an ACL. The file is owned by root with mode 600 before the ACL.
7. On `/dev/vdb`, create a 300 MiB XFS partition mounted by UUID at `/mnt/data`.
8. On `/dev/vdc`, create volume group `vgdata` with 8 MiB extents, and logical volume `lvdata` of 50 extents, formatted ext4 and mounted at `/mnt/lvdata`.
9. Add 128 MiB of swap on unused space, without disturbing existing swap.
10. Serve `/var/www/html/index.html`, containing `service up`, with httpd on port **8400**, reachable from outside.
11. As `raj`, run `logger -t beat alive` every day at **14:30** with cron.
12. Make the system journal persistent.
13. Configure chrony to use `time.google.com`.
14. Create `/usr/local/bin/dirs.sh`: given a directory, print the number of subdirectories directly inside it. With no argument, exit 3.
15. Find every file under `/etc` whose name ends in `.conf` and save the sorted list to `/root/confs.txt`.
16. Create `/root/repos.tar.gz`, a gzip archive of `/etc/yum.repos.d`.

Reboot, then run `sudo ./check-mock-02.sh`.

## If you lose marks

| Task | Module | Task | Module |
|------|--------|------|--------|
| 1 | 07 | 10 | 05, 11, 12 |
| 2 to 6 | 04 | 11, 13 | 14 |
| 7 | 09 | 12 | 13 |
| 8, 9 | 10 | 14 | 16 |
| 15 | 02, 03 | 16 | 03 |
