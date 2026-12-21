# Part 04: Processes and System State

**Concept.** A process is a running program with a PID, an owner, and a parent. A service is a long-running process managed by systemd.

**Why it matters.** You cannot spot an unusual process until you know the usual ones.

| Command | Purpose |
|---------|---------|
| `ps aux` | Every process |
| `ps -ef --forest` | Parents and children |
| `top` | Live view (`q` quits) |
| `pgrep -a NAME` | Find by name |
| `systemctl list-units --type=service --state=running` | Running services |
| `uptime` / `free -h` | Load / memory |

**Practice.** Run `../commands/rhcsa-processes-lab.sh`, then:

1. Find your shell's PID with `echo $$`, and its parent with `ps -o ppid= -p $$`.
2. Start `sleep 300 &`, find it with `pgrep`, and stop it with `kill`.
3. Name the process with PID 1.

**Check yourself.** What is the difference between a program and a process? Who owns most system services?

*Answers: a program is a file and a process is a running instance of it. Root, or a dedicated service account.*
