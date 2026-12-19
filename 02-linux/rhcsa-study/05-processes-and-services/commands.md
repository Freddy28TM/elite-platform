# Module 05: Processes and Services - Commands

Taken from the lessons, which explain each one.

## Processes, Priority, and tuned

| Command | What it does |
|---------|--------------|
| `ps -eo pid,ppid,user,ni,%cpu,%mem,cmd --sort=-%cpu` | List processes, busiest first |
| `top` | Live view; `P` sorts by CPU, `M` by memory, `k` kills, `r` renices |
| `pgrep -a NAME` | Find PIDs by name |
| `kill PID` | Send TERM (15) |
| `kill -9 PID` | Send KILL (9), the last resort |
| `pkill -u USER NAME` | Signal by owner and name |
| `nice -n 10 CMD` | Start with lower priority |
| `renice -n 5 -p PID` | Change a running process |
| `tuned-adm list` / `active` / `recommend` | See tuning profiles |
| `tuned-adm profile NAME` | Switch profile |

## Services, Targets, Bootloader, and Root Recovery

| Command | What it does |
|---------|--------------|
| `systemctl status UNIT` | State and recent log lines |
| `systemctl enable --now UNIT` | Start now and at every boot |
| `systemctl disable --now UNIT` | Stop now and at boot |
| `systemctl reload UNIT` | Re-read configuration without stopping |
| `systemctl mask UNIT` | Prevent any start |
| `systemctl --failed` | List failed units |
| `systemctl edit UNIT` | Create an override safely |
| `systemctl get-default` / `set-default TARGET` | Default boot target |
| `systemctl isolate TARGET` | Change target now |
| `grubby --info=ALL` | Show kernel entries and arguments |
| `grubby --update-kernel=ALL --args="X"` | Add a kernel argument (`--remove-args` removes it) |
