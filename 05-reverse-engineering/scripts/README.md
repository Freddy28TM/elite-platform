# 05-reverse-engineering/scripts — Analysis helpers

Convenience wrappers around the reverse-engineering toolchain. They read a
binary and print findings; they do not modify the target.

| Script | What it does |
|--------|--------------|
| `bin_info.sh` | Quick triage: file type, architecture, protections |
| `r2_analyze.sh` | Scripted radare2 analysis pass |
| `dynamic_analyze.sh` | Dynamic analysis helper (ltrace/strace/gdb) |
| `string_analyzer.py` | Pull interesting strings out of a binary |
| `vuln_scanner.py` | Flag risky patterns (unsafe libc calls, etc.) |

Point them only at local lab binaries such as those in `../samples/`.
