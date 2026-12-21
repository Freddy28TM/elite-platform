---
title: Writing Safe Bash Scripts
status: draft
level: beginner
time: 90 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/02-shell-and-command-line/lessons/part-08-final-review]
tools: [bash, test, shellcheck]
lab-safe: yes
---

# Part 01: Writing Safe Bash Scripts

> After this lesson you can write a script that takes arguments, checks them, loops over data, and reports success or failure correctly.

## 1. Concept

A script is a list of commands saved in a file, like a recipe card. Every command returns an **exit status**: 0 means success, anything else means failure. Conditions in bash test that status.

## 2. Why it matters

- **Defender's view:** repeatable scripts give consistent checks and evidence.
- **Attacker's view:** unquoted variables and unchecked input in scripts run by root are exploitable.

## 3. Essential commands

| Syntax | What it does |
|--------|--------------|
| `$1` `$#` `"$@"` `$?` | First argument, count, all arguments, last status |
| `out=$(command)` | Capture output |
| `if [[ -f "$f" ]]; then ... fi` | Condition |
| `for x in "$@"; do ... done` | Loop over a list |
| `while IFS=: read -r a b; do ... done < FILE` | Loop over lines |
| `case "$1" in start) ... ;; esac` | Choose between values |
| `exit N` | End with a status |
| `bash -n FILE` / `bash -x FILE` | Check syntax / trace |
| `shellcheck FILE` | Find common mistakes |

Tests: `-f` file, `-d` directory, `-z` empty, `-n` not empty, `-eq` equal numbers, `=` equal text.

## 4. Demonstration

`make-users.sh` reads `name:group` lines and is safe to run twice:

```bash
#!/usr/bin/env bash
# make-users.sh - create users from a file of name:group lines.
# usage: sudo ./make-users.sh FILE
set -uo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 FILE" >&2
  exit 2
fi
if [[ ! -r "$1" ]]; then
  echo "cannot read: $1" >&2
  exit 1
fi

failed=0
while IFS=: read -r name group; do
  [[ -z "$name" || "$name" == \#* ]] && continue
  getent group "$group" >/dev/null || groupadd "$group"
  if id "$name" &>/dev/null; then
    echo "exists:  $name"
  elif useradd -G "$group" "$name"; then
    echo "created: $name"
  else
    echo "failed:  $name" >&2
    failed=1
  fi
done < "$1"
exit "$failed"
```

Notice the quotes around every variable, errors sent to `>&2`, and a useful exit status.

## 5. Hands-on practice

1. Write `greet.sh`: print `hello NAME` for each argument, and exit 2 when there are none.
2. Write `bigfiles.sh DIR SIZE`: list files over SIZE, with an error if DIR is missing.
3. Write `svc.sh UNIT...`: report whether each unit is active, and exit 1 if any is not.
4. Run `make-users.sh` twice on the VM and confirm the second run changes nothing.

## 6. Verification

- [ ] `bash -n` and `shellcheck` report nothing for each script.
- [ ] `echo $?` shows 2 for wrong usage and 0 for success.
- [ ] File names with spaces work.

## 7. Check yourself

1. What is the difference between `"$@"` and `$*`?
2. Why quote `"$file"`?
3. How do you test whether a command succeeded?

## 8. Ethics and safety note

Test scripts in a scratch directory first. Give anything destructive a dry-run mode, and never put a password in a script.

## 9. Documentation

Keep your scripts in `labs/`. Commit with `rhcsa: complete module 16 (bash automation)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `Permission denied` | Not executable | `chmod +x FILE` |
| `bad interpreter ... ^M` | Windows line endings | `sed -i 's/\r$//' FILE` |
| `[[: not found` | Run with `sh` | Run with `bash` |

## Further reading

- `man bash`, `help test`, `help read`

## Answers

1. `"$@"` keeps each argument separate; unquoted `$*` splits them on spaces.
2. Otherwise the shell splits it on spaces and expands wildcards.
3. Use it directly: `if command; then`. `$?` also holds the status.
