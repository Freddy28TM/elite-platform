# 05: Reverse Engineering and Exploit Development

Track D of `01-docs/CURRICULUM.md`. Understand binaries, then learn — in your own lab, on binaries you compiled or are permitted to study — how memory-corruption bugs work and how modern protections stop them.

**The one rule, applied here:** only analyse software you wrote, CTF binaries, or samples you are explicitly allowed to study. Never exploit software you do not own. See `01-docs/ETHICS-AND-LEGAL.md`.

| # | Module | Lesson | Also see | Status |
|---|--------|--------|----------|--------|
| D.01 | Binary basics (ELF, assembly, calling conventions) | [lessons/01](lessons/01-binary-basics.md) | `scripts/bin_info.sh`, `analysis/static/` | draft |
| D.02 | Static and dynamic analysis (Ghidra, radare2, GDB) | [lessons/02](lessons/02-static-and-dynamic-analysis.md) | `scripts/r2_analyze.sh`, `scripts/dynamic_analyze.sh` | draft |
| D.03 | Memory corruption (stack buffer overflow) | [lessons/03](lessons/03-memory-corruption-stack-overflow.md) | [writeup](../14-documentation/writeups/01-buffer-overflow-advanced-vuln.md), `exploits/buffer-overflow/` | draft |
| D.04 | Protections (NX, canary, ASLR, PIE) | [lessons/04](lessons/04-protections-and-mitigations.md) | `samples/with_*` | draft |
| D.05 | ROP and ret2libc | [lessons/05](lessons/05-rop-and-ret2libc.md) | [writeup](../14-documentation/writeups/02-ret2libc-ctf.md), `exploits/rop/` | draft |
| D.06 | Format strings and heap | [lessons/06](lessons/06-format-strings-and-heap.md) | `exploits/format-string/`, `exploits/heap/` | draft |
| D.07 | CTF practice | [lessons/07](lessons/07-ctf-practice.md) | `practice/ctf/` | draft |

## Lab setup

The exploit-dev labs need modern tooling (pwntools, GDB with pwndbg/GEF, radare2 or Ghidra). The `05-reverse-engineering/venv` holds pwntools; activate it for the Python exploits. Build practice binaries yourself so you control their protections:

```bash
# Examples of each protection level (compile your own; samples/ already has these)
gcc -fno-stack-protector -z execstack -no-pie vuln.c -o no_protection
gcc -fstack-protector-all                        vuln.c -o with_canary
gcc            -z noexecstack                     vuln.c -o with_nx
gcc            -pie -fPIE                          vuln.c -o with_pie
gcc -fstack-protector-all -z noexecstack -pie -fPIE vuln.c -o with_all
```

## Why defenders care

Every protection here is a compiler/OS mitigation. Knowing how each is bypassed tells a defender why `-fstack-protector-strong`, full RELRO, PIE, and ASLR all matter together — and why a single missing flag (seen in a `checksec` baseline) is a finding.
