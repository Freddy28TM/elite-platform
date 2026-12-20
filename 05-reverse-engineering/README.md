# 05: Reverse Engineering and Exploit Development

Track D of `01-docs/CURRICULUM.md`. Understand binaries, then learn — in your own lab, on binaries you compiled or are permitted to study — how memory-corruption bugs work and how modern protections stop them.

**The one rule, applied here:** only analyse software you wrote, CTF binaries, or samples you are explicitly allowed to study. Never exploit software you do not own. See `01-docs/ETHICS-AND-LEGAL.md`.

| # | Module | Where it lives | Status |
|---|--------|----------------|--------|
| D.01 | Binary basics (ELF, assembly, calling conventions) | `scripts/bin_info.sh`, `disassembly/`, `analysis/static/` | draft |
| D.02 | Static and dynamic analysis (Ghidra, radare2, GDB) | `scripts/r2_analyze.sh`, `scripts/dynamic_analyze.sh` | draft |
| D.03 | Memory corruption (stack buffer overflow) | [writeup](../14-documentation/writeups/01-buffer-overflow-advanced-vuln.md), `exploits/buffer-overflow/` | draft |
| D.04 | Protections (NX, canary, ASLR, PIE) | [lessons/01](lessons/01-protections-and-mitigations.md) | draft |
| D.05 | ROP and ret2libc | [writeup](../14-documentation/writeups/02-ret2libc-ctf.md), `exploits/rop/` | draft |
| D.06 | Format strings and heap | [lessons/02](lessons/02-format-strings-and-heap.md) | draft |
| D.07 | CTF practice | [lessons/03](lessons/03-ctf-practice.md), `practice/ctf/` | draft |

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
