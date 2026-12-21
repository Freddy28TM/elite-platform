# Break and Fix Drills

Snapshot first. Create the fault, reboot or wait a day so you forget the details, then repair it using module 13's method. Time yourself.

| # | Create the fault (lab VM only) | Symptom | Target |
|---|--------------------------------|---------|--------|
| 1 | Add `UUID=0000-0000 /mnt/none xfs defaults 0 0` to `/etc/fstab` | Boot stops in emergency mode | 10 min |
| 2 | `sudo chcon -t user_home_t /var/www/html/index.html` | Web page returns 403 | 5 min |
| 3 | Set the connection's DNS to `192.0.2.1` with automatic DNS ignored | Names fail, addresses work | 5 min |
| 4 | `sudo systemctl mask httpd` | Service will not start | 3 min |
| 5 | `sudo chmod 700 /srv` | Users cannot reach a shared directory | 5 min |
| 6 | Set an unknown root password | No root login | 10 min |

For each, record the symptom, the evidence, the cause, the fix, and how you confirmed it.

<details><summary>Repairs</summary>

1. Log in at the emergency prompt, `mount -o remount,rw /`, remove the line, `systemctl daemon-reload`, reboot.
2. `restorecon -v /var/www/html/index.html`.
3. Correct `ipv4.dns`, set `ipv4.ignore-auto-dns no`, then `nmcli con up NAME`.
4. `systemctl unmask httpd`, then `systemctl enable --now httpd`.
5. `namei -l` shows the blocked directory; `chmod 755 /srv`.
6. Module 05, part 02.

</details>
