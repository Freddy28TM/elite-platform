---
title: Processes, Priority, and tuned
status: draft
level: beginner
time: 60 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/04-users-groups-and-permissions/lessons/part-02-permissions-and-acls]
tools: [ps, top, pgrep, kill, nice, renice, tuned-adm]
lab-safe: yes
---

# Part 01: Processes, Priority, and tuned

> After this lesson you can find what is using the CPU or memory, change its priority, stop it cleanly, and choose a tuning profile.

## 1. Concept

A **process** is a running program with a number (PID), an owner, and a parent (PPID). A **signal** is a short message to it: TERM is a polite request to finish, KILL is pulling the plug.

The **nice** value runs from -20 (greedy) to 19 (very polite). Higher nice means lower priority. Only root may lower it.

## 2. Why it matters

- **Defender's view:** you must know what normal looks like to notice an odd parent, path, or owner.
- **Attacker's view:** malicious processes often borrow ordinary-looking names.

## 3. Essential commands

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

## 4. Demonstration

*Illustrative output.*

```text
$ nice -n 10 sha256sum /dev/zero &
[1] 2481
$ ps -o pid,ni,%cpu,cmd -p 2481
    PID  NI %CPU CMD
   2481  10 99.0 sha256sum /dev/zero
$ renice -n 15 -p 2481
2481 (process ID) old priority 10, new priority 15
$ kill 2481
```

It used 99% of a CPU despite its nice value because nothing was competing. Priority only matters under contention.

```bash
sudo dnf install -y tuned
sudo systemctl enable --now tuned
tuned-adm recommend
sudo tuned-adm profile virtual-guest
tuned-adm active
```

## 5. Hands-on practice

1. Start two `sha256sum /dev/zero` jobs on one CPU, with nice 0 and 15, using `taskset -c 0`. Compare them in `top`.
2. Renice the first to 10, then stop both with `pkill sha256sum`.
3. Find the five largest processes by memory.
4. Switch tuned to `balanced`, then back to the recommended profile.

## 6. Verification

- [ ] `pgrep sha256sum` prints nothing.
- [ ] `tuned-adm active` shows the recommended profile.

## 7. Check yourself

1. Why try TERM before KILL?
2. Can an ordinary user change nice from 10 to 5?
3. What is a zombie process?

## 8. Ethics and safety note

Check with `pgrep -a` before using `pkill`. On shared systems, do not kill processes you do not own or understand.

## 9. Documentation

Commit with `rhcsa: complete module 05 part 01 (processes)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `kill -9` has no effect | Process is in state `D`, waiting on I/O | Fix the storage or network problem |
| Process returns after being killed | systemd restarts it | `systemctl stop UNIT` |

## Further reading

- `man 7 signal`, `man tuned-adm`

## Answers

1. TERM lets the program save data and clean up. KILL cannot be caught.
2. Normally no. Lowering nice needs root or a configured limit.
3. A finished process whose parent has not yet collected its exit status.
