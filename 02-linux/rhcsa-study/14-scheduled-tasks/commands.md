# Module 14: Scheduled Tasks - Commands

Taken from the lessons, which explain each one.

## cron, at, systemd Timers, and Time Sync

| Command | What it does |
|---------|--------------|
| `crontab -e` / `-l` / `-r` | Edit / list / **remove all** your jobs |
| `crontab -u USER -l` | Another user's jobs (root) |
| `at 22:30` / `atq` / `atrm N` | Add / list / remove a one-time job |
| `systemctl list-timers` | Timers and their next run |
| `systemd-analyze calendar "SPEC"` | Test a timer schedule |
| `timedatectl set-timezone ZONE` | Set the timezone |
| `chronyc sources -v` / `tracking` | Time servers / accuracy |

Cron fields are: minute, hour, day of month, month, day of week.

```text
30 2 * * 1-5   /usr/local/bin/report.sh     # 02:30, Monday to Friday
*/10 * * * *   /usr/local/bin/check.sh      # every 10 minutes
```

Files in `/etc/cron.d/` have an extra field for the user, before the command. If both day fields are restricted, cron runs when **either** matches.
