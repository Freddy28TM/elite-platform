# Module 13: Logs and Troubleshooting - Commands

Taken from the lessons, which explain each one.

## Journals, Log Files, and a Troubleshooting Method

| Command | What it does |
|---------|--------------|
| `journalctl -u UNIT -b` | One service, this boot |
| `journalctl -p err -b` | Errors and worse |
| `journalctl --since "1 hour ago"` | By time |
| `journalctl -f` | Follow live |
| `journalctl --list-boots` | Boots on record |
| `journalctl -b -1` | Previous boot |
| `journalctl -k` / `dmesg -T` | Kernel messages |
| `journalctl --disk-usage` | Space used |
| `tail -f FILE` | Follow a text log |
| `logger -t TAG "text"` | Write a test message |
| `last` / `lastb` | Successful / failed logins |
