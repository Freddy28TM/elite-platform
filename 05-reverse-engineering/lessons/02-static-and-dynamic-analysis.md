---
title: Static and Dynamic Analysis (Ghidra, radare2, GDB)
status: draft
level: intermediate
time: 120 min
created: 2026-12-20
prerequisites: [05-reverse-engineering/lessons/01-binary-basics]
tools: [ghidra, radare2, gdb, pwndbg, ltrace, strace]
lab-safe: yes
---

# Module D.02 — Static and Dynamic Analysis (Ghidra, radare2, GDB)

> After this lesson you can analyse a binary two ways — reading it without running it (static) and watching it run (dynamic) — using Ghidra/radare2 for structure and GDB for live state.

## 1. Concept

Two complementary approaches:

- **Static analysis:** examine the binary *without executing it* — disassembly, decompilation, strings, cross-references. Safe (nothing runs), complete (you see all code paths), but you must reason about behaviour yourself. Tools: **Ghidra** (decompiler → C-like pseudocode), **radare2**/**rizin** (scriptable CLI).
- **Dynamic analysis:** *run it under observation* — breakpoints, registers, memory, syscalls. You see real values and the actual path taken, but only the paths you trigger. Tools: **GDB** (with **pwndbg**/**GEF**), **ltrace** (library calls), **strace** (syscalls).

Analogy: static analysis is reading a recipe to understand the dish; dynamic analysis is standing in the kitchen watching it cooked. You need both — the recipe shows every option, the watching shows what actually happened.

New terms (→ `01-docs/GLOSSARY.md`): **disassembler vs decompiler**, **cross-reference (xref)**, **breakpoint**, **watchpoint**, **syscall trace**.

## 2. Why it matters

- **Defender's view:** malware analysis is exactly this loop — static triage to decide if it's safe to detonate, then dynamic analysis in a sandbox to capture behaviour and IOCs.
- **Attacker's view:** you locate the vulnerable function and the win condition statically, then confirm offsets and addresses dynamically in GDB before writing the exploit (D.03+).

## 3. Essential commands

| Tool / command | What it does |
|---------|--------------|
| `ghidra` → import → Auto Analyze | Decompile to readable pseudocode; follow xrefs |
| `r2 -A BIN` | radare2, analyse all |
| `aaa` / `afl` / `pdf @ main` | r2: analyse; list functions; disasm a function |
| `axt @ sym.secret_function` | r2: who references this function (xrefs) |
| `gdb -q BIN` + `pwndbg` | Live debugging with exploit-friendly views |
| `break *ADDR` / `run ARGS` | Set breakpoint; start |
| `info registers` / `x/20gx $rsp` | Inspect registers / stack memory |
| `ltrace ./BIN` / `strace ./BIN` | Trace library calls / syscalls |

The repo wraps common runs: `scripts/r2_analyze.sh BIN` and `scripts/dynamic_analyze.sh BIN`.

## 4. Demonstration

**Static (radare2)** — find the hidden function and who calls it in `advanced_vuln`:

```bash
r2 -A samples/advanced_vuln
```

```text
[0x00401060]> afl | grep secret
0x00401156    1 ...  sym.secret_function
[0x00401060]> pdf @ sym.secret_function
  ...
  call sym.imp.system          ; system("/bin/sh")
[0x00401060]> axt @ sym.secret_function
(nothing)                      ; nobody calls it — we must redirect execution here
```

Static analysis already tells the whole plan: `secret_function` at `0x401156` runs `system("/bin/sh")` and is never called — so the exploit must force a jump to it.

**Dynamic (GDB + pwndbg)** — confirm the overflow offset live:

```bash
gdb -q samples/advanced_vuln
```

```text
pwndbg> cyclic 200
pwndbg> run $(python3 -c 'print("A"*200)')      # or feed the cyclic pattern
Program received signal SIGSEGV
pwndbg> # RSP/return address now holds pattern bytes
pwndbg> cyclic -l 0x6161616c            # look up the crashing value -> offset = 72
```

What to notice: static analysis found *what* to do (jump to `0x401156`) and dynamic analysis found *the exact offset* to the saved return address. That combination is the input to D.03. **Only ever run unknown samples in an isolated lab** — dynamic analysis executes the code.

## 5. Hands-on practice

Target: *the repo's own samples (or a CTF binary you're allowed to study).*

1. Open `advanced_vuln` in Ghidra; read the decompiled `main`, `vulnerable_function`, and `secret_function`.
2. In radare2, list functions (`afl`), disassemble `secret_function` (`pdf`), and check xrefs (`axt`).
3. In GDB+pwndbg, break at `vulnerable_function`, run with input, and inspect `$rsp` and the saved return address.
4. Use a cyclic pattern to find the overflow offset; record it.
5. `ltrace ./advanced_vuln AAAA` and note the `strcpy` call.

## 6. Verification

- [ ] I decompiled a function and understood it in Ghidra.
- [ ] I found a function and its xrefs in radare2.
- [ ] I inspected live registers/stack in GDB.
- [ ] I recovered the overflow offset dynamically.

## 7. Check yourself

1. One advantage and one limitation of static analysis; same for dynamic.
2. What is a decompiler giving you that a disassembler isn't?
3. Why run unknown samples only in an isolated lab?
4. How did static + dynamic together produce everything D.03 needs?

(Answers at the bottom.)

## 8. Ethics and safety note

Dynamic analysis executes code — for unknown samples use an isolated, snapshotted VM with no network. Only study binaries you wrote, CTF challenges, or samples you're authorised to analyse. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save the Ghidra decompilation notes, r2 session, and GDB offset to `analysis/static/` and `analysis/dynamic/`. Commit:

```bash
git add -A && git commit -m "rev-eng: add D.02 (static and dynamic analysis)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Ghidra analysis thin | Stripped binary | Rely on xrefs/strings; rename as you learn functions |
| r2 functions missing | No auto-analysis | Run `aaa` (or `r2 -A`) |
| pwndbg not loaded | Not installed | Install pwndbg/GEF; or use plain gdb commands |
| `cyclic -l` no match | Wrong register/value | Read the exact 4/8 bytes at the crash; 32 vs 64-bit differs |

## Further reading

- Ghidra docs; radare2 book; pwndbg docs; `scripts/r2_analyze.sh`, `scripts/dynamic_analyze.sh`; next: D.03.

## Answers

1. Static: sees all paths, runs nothing (safe) / you must infer behaviour. Dynamic: shows real values on the path taken / only covers triggered paths and executes the code.
2. Readable C-like pseudocode reconstructed from machine code, instead of raw assembly instructions.
3. It executes the binary, which could be malicious; isolation + snapshots contain any damage.
4. Static gave the target address and win condition; dynamic gave the precise offset to the return address — together the full exploit recipe.
