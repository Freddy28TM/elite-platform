# Module 16: Bash Automation - Commands

Taken from the lessons, which explain each one.

## Writing Safe Bash Scripts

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
