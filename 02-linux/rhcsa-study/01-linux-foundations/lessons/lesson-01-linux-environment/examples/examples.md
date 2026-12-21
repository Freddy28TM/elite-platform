# Lesson 01 Examples

```bash
# One-line system summary
echo "$(hostname) | $(uname -r) | $(. /etc/os-release && echo "$PRETTY_NAME")"

# Accounts that can log in
grep -Ev '(nologin|false)$' /etc/passwd | cut -d: -f1,7

# Five largest processes by memory
ps -eo pid,user,%mem,comm --sort=-%mem | head -6

# Mode in numbers and letters
stat -c '%a %A %n' /etc/passwd /tmp
```
