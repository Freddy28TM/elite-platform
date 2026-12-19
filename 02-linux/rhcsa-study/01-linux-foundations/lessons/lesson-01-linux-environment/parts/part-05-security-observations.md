# Part 05: Security Observations

**Concept.** An observation states what you saw, the evidence, and what it means. It is not a guess and not an attack.

| Look at | Command | Normal result |
|---------|---------|---------------|
| Password hashes | `ls -l /etc/shadow` | Not readable by others |
| Shared directory | `ls -ld /tmp` | Ends in `t`, the sticky bit |
| setuid programs | `find /usr/bin -perm -4000 -type f` | A short, known list |
| Listening ports | `ss -tln` | Only services you expect |

**Practice.** Run `../commands/rhcsa-security-lab.sh` and write three observations:

```text
Observation: /tmp has mode 1777
Evidence:    drwxrwxrwt root root /tmp
Meaning:     anyone can create files there, but only delete their own
```

**Check yourself.** Is a setuid file always a fault? What does the sticky bit prevent?

*Answers: no, programs such as `passwd` need it, but an unexpected one deserves a look. Users deleting each other's files.*
