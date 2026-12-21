# Module 12: SELinux - Commands

Taken from the lessons, which explain each one.

## SELinux Modes, Contexts, Ports, and Booleans

| Command | What it does |
|---------|--------------|
| `getenforce` / `setenforce 0\|1` | Show / change the mode until reboot |
| `ls -Z` / `ps -eZ` | File / process contexts |
| `semanage fcontext -a -t TYPE 'REGEX'` | Record the correct label for a path |
| `restorecon -Rv PATH` | Apply the recorded labels |
| `semanage port -l` | Port labels |
| `semanage port -a -t TYPE -p tcp PORT` | Label a port |
| `getsebool -a` / `setsebool -P NAME on` | List / set booleans (`-P` persists) |
| `ausearch -m AVC -ts recent` | Recent denials |
| `semanage fcontext -l -C` | Your local label changes |

The persistent mode is set by `SELINUX=` in `/etc/selinux/config`. `chcon` changes a label only until the next relabel, so use `semanage fcontext` with `restorecon`.
