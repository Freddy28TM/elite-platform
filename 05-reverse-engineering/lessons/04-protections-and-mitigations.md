---
title: Protections: NX, Stack Canary, ASLR, PIE
status: draft
level: advanced
time: 120 min
created: 2026-12-20
prerequisites: [05-reverse-engineering/lessons/03-memory-corruption-stack-overflow]
tools: [checksec, gdb, pwntools, readelf]
lab-safe: yes
---

# Module D.04: Protections (NX, Stack Canary, ASLR, PIE)

> After this lesson you can identify which protections a binary has, explain what each stops, and describe the lab technique that defeats each — on binaries you compiled yourself.

## 1. Concept

Modern systems stack several independent defences against memory-corruption exploits. Each blocks one step of a classic attack:

| Protection | What it stops | Lab bypass idea |
|-----------|---------------|-----------------|
| **NX / DEP** | Running code you wrote onto the stack | Reuse existing code: ret2libc / ROP (D.05) |
| **Stack canary** | Silent stack-buffer overflow (detects overwrite before return) | Leak the canary, or overflow a non-adjacent path |
| **ASLR** | Knowing where things are (randomises addresses each run) | Leak an address at runtime to defeat the randomness |
| **PIE** | Knowing where the *program* is (randomises the binary too) | Leak a code address; compute the base |
| **RELRO (full)** | Overwriting the GOT | Target something else; full RELRO closes this path |

No single one is sufficient; together they make exploitation much harder and often require an **information leak** first.

## 2. Why it matters

- **Defender's view:** these are free wins from the compiler and loader. A `checksec` baseline that shows a missing one (e.g. no canary, no PIE) is a real finding — pair with `02-linux/rhcsa-study/18-security-application/lessons/part-01-hardening-and-baselines.md`.
- **Attacker's view (lab):** understanding the layers tells you what you must leak or reuse, and why "just inject shellcode" stopped working around 2004.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `checksec --file=BIN` | Show NX, canary, PIE, RELRO at a glance |
| `readelf -lW BIN \| grep GNU_STACK` | `RWE` = executable stack (no NX); `RW` = NX on |
| `readelf -d BIN \| grep -i bind_now` | Full RELRO indicator |
| `cat /proc/sys/kernel/randomize_va_space` | ASLR level (2 = full) |
| `gdb -q BIN` + `pwndbg`/`gef` | Inspect canary, mappings at runtime |

## 4. Demonstration

*On the repo's own sample binaries (you built equivalents in setup).* Compare protection levels:

```bash
checksec --file=samples/vulnerable_no_protection
checksec --file=samples/with_canary
checksec --file=samples/with_all
```

```text
# illustrative
vulnerable_no_protection: No canary  NX disabled  No PIE   Partial RELRO
with_canary:              Canary     NX enabled   PIE      Full RELRO
with_all:                 Canary     NX enabled   PIE      Full RELRO
```

**NX in one line:** on `vulnerable_no_protection` the stack is `RWE`, so injected shellcode can run; on `with_nx` it is `RW`, so it cannot — you must reuse existing code (ROP, D.05).

**ASLR you can watch:** addresses move between runs when ASLR is on.

```bash
cat /proc/sys/kernel/randomize_va_space          # expect 2 (full)
for i in 1 2; do gdb -q -batch -ex 'break main' -ex run -ex 'info proc mappings' samples/with_pie 2>/dev/null | grep -m1 with_pie; done
```

Two different base addresses means PIE+ASLR are working; this is why an exploit needs a leak to learn the real address. (Disabling ASLR for study: `setarch -R ./bin` runs one process with it off — lab only, never a system-wide change.)

## 5. Hands-on practice

1. Run `checksec` on all `samples/with_*` and `vulnerable_no_protection`; tabulate the protections.
2. Compile your own `vuln.c` at each protection level (setup section) and confirm with `checksec`.
3. Show the stack is `RWE` vs `RW` with `readelf` for a no-NX vs NX binary.
4. Demonstrate address randomisation across two runs of a PIE binary.
5. For each protection, write one sentence: what it stops, and what an attacker must therefore do.

## 6. Verification

- [ ] I can read a `checksec` line and name every protection.
- [ ] I showed executable-vs-non-executable stack from the ELF headers.
- [ ] I observed ASLR moving addresses between runs.
- [ ] I can state the bypass category for each protection.

## 7. Check yourself

1. Why did NX make classic "inject shellcode on the stack" fail, and what replaced it?
2. What must you usually obtain before you can beat ASLR?
3. What is the difference between ASLR and PIE?
4. Why is a stack canary not enough on its own?

## 8. Ethics and safety note

Everything here is on binaries you compiled or CTF samples. Do not disable ASLR or other protections system-wide, and never apply these techniques to software you do not own. The goal is understanding the defences, which is as much a defender's skill as an attacker's.

## 9. Documentation

Record your `checksec` table and observations in `reports/`. Writeups go in `14-documentation/writeups/`. Commit:

```bash
git add -A && git commit -m "rev-eng: complete D.04 (protections and mitigations)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `checksec: command not found` | Not installed | `pip install pwntools` (provides checksec) or `apt install checksec` |
| Addresses don't change | ASLR off, or run under gdb without it | Check `randomize_va_space`; run the binary directly |
| `with_pie` won't break at main | PIE base differs | Use pwndbg/gef which handle PIE breakpoints |

## Further reading

- The ret2libc writeup (D.05); "Smashing the Stack" (historical); the pwntools and pwndbg docs

## Answers

1. NX made the stack non-executable, so injected code couldn't run; attackers switched to reusing existing executable code (ret2libc, then ROP).
2. An information leak that reveals a real runtime address, defeating the randomisation.
3. ASLR randomises library/stack/heap locations; PIE additionally randomises the program's own code, needing a code leak too.
4. It only detects *contiguous* stack overflows before return; leaks, non-linear writes, or other bug classes can sidestep it.
