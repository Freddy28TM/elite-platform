---
title: cron, at, systemd Timers, and Time Sync
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/13-logs-and-troubleshooting/lessons/part-01-journals-logs-and-method]
tools: [crontab, at, systemctl, timedatectl, chronyc]
lab-safe: yes
---

# Part 01: cron, at, systemd Timers, and Time Sync

> After this lesson you can schedule work once or repeatedly, prove it ran, and keep the clock accurate.

## 1. Concept

| Tool | Best for |
|------|----------|
| `at` | One time, later |
| `cron` | Simple repeating jobs |
| systemd timer | Repeating jobs with logging and catch-up |

**chrony** keeps the clock in step with time servers. Schedules, logs, and certificates all depend on it.

## 2. Why it matters

- **Defender's view:** accurate clocks let you line up events from several machines. Scheduled jobs belong in the baseline.
- **Attacker's view:** a hidden scheduled job is a common way to stay on a system.

## 3. Essential commands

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

## 4. Demonstration

A service and its timer:

```bash
sudo tee /etc/systemd/system/lab-stamp.service >/dev/null <<'UNIT'
[Unit]
Description=Write a time stamp to the journal
[Service]
Type=oneshot
ExecStart=/usr/bin/logger -t lab-stamp "timer ran"
UNIT
sudo tee /etc/systemd/system/lab-stamp.timer >/dev/null <<'UNIT'
[Unit]
Description=Run lab-stamp every five minutes
[Timer]
OnCalendar=*:0/5
Persistent=true
[Install]
WantedBy=timers.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now lab-stamp.timer
systemctl list-timers lab-stamp.timer
journalctl -t lab-stamp
```

Enable the **timer**, not the service. `Persistent=true` runs a missed job after the machine has been off.

Time synchronisation:

```bash
sudo dnf install -y chrony
echo 'server pool.ntp.org iburst' | sudo tee -a /etc/chrony.conf
sudo systemctl enable --now chronyd
sudo systemctl restart chronyd
chronyc sources
timedatectl
```

## 5. Hands-on practice

1. As `student`, add a cron job that runs `logger -t cronlab hi` every two minutes, and find it in the journal.
2. Schedule an `at` job for five minutes ahead (`dnf install at`, enable `atd`), then list and remove it.
3. Build the timer above, then change it to 02:30 daily, checking with `systemd-analyze calendar`.
4. Set the timezone to your own, and confirm chrony has a source marked `*`.
5. Remove the practice jobs.

## 6. Verification

- [ ] The journal shows the cron job and the timer running.
- [ ] `timedatectl` reports the clock as synchronised.

## 7. Check yourself

1. What does `0 4 1 * *` mean?
2. A script works by hand but fails in cron. What is the usual cause?
3. What does `iburst` do?

## 8. Ethics and safety note

`crontab -r` deletes everything without asking; save a copy with `crontab -l > FILE` first. Scripts run by root must not be writable by anyone else.

## 9. Documentation

Commit with `rhcsa: complete module 14 (scheduled tasks and time)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Cron job does nothing | Short `PATH`, or `%` not escaped | Use full paths and write `\%` |
| User cannot use cron | Listed in `/etc/cron.deny` | Correct the allow or deny file |
| `chronyc sources` shows `?` | Server unreachable | Check DNS and outbound UDP 123 |

## Further reading

- `man 5 crontab`, `man systemd.timer`, `man 7 systemd.time`, `man chrony.conf`

## Answers

1. 04:00 on the first day of every month.
2. Cron has a minimal environment. Use full paths and set any variables needed.
3. It sends several requests at startup, so the first sync is quicker.
