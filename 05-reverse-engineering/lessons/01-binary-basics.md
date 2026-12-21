---
title: Binary Basics — ELF, Assembly, Calling Conventions
status: draft
level: intermediate
time: 120 min
created: 2026-12-20
prerequisites: [02-linux/rhcsa-study/02-shell-and-command-line]
tools: [file, readelf, objdump, nm, gdb]
lab-safe: yes
---

# Module D.01 — Binary Basics (ELF, Assembly, Calling Conventions)

> After this lesson you can describe the structure of an ELF binary, read enough x86-64 assembly to follow a function, and explain how arguments, the stack, and the return address work when one function calls another.

## 1. Concept

A compiled Linux program is an **ELF** (Executable and Linkable Format) file: a header, plus sections like `.text` (code), `.data`/`.bss` (variables), `.rodata` (constants), `.plt`/`.got` (calls into libraries). The CPU runs machine code; **assembly** is its human-readable form. To call a function, code follows a **calling convention** — on Linux x86-64 (System V AMD64): the first six integer arguments go in `rdi, rsi, rdx, rcx, r8, r9`, the return value comes back in `rax`, and a `call` pushes the **return address** onto the **stack** so `ret` knows where to go back.

Analogy: the ELF is a labelled shipping container (code in one compartment, data in another, a manifest at the front). The calling convention is the agreed procedure for handing a package between workers: which hands hold what, and where you note the address to return it to.

New terms (→ `01-docs/GLOSSARY.md`): **ELF**, **section vs segment**, **register**, **the stack**, **return address**, **calling convention**, **endianness**, **PLT/GOT**.

## 2. Why it matters

- **Defender's view:** malware triage starts here — reading an ELF's sections, imports, and strings tells you what a sample can do before you ever run it.
- **Attacker's view:** every memory-corruption exploit (D.03–D.06) is about controlling what lands in a register or on the stack. You cannot exploit what you cannot read.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `file BIN` | ELF? arch? 32/64-bit? statically linked? stripped? |
| `readelf -h BIN` | ELF header: entry point, type, machine |
| `readelf -S BIN` | Section headers (`.text`, `.data`, `.got`, ...) |
| `readelf -l BIN` | Program headers / segments (what gets loaded) |
| `nm BIN` | Symbols (function/variable names) — empty if stripped |
| `objdump -d -M intel BIN` | Disassemble `.text` in Intel syntax |
| `objdump -s -j .rodata BIN` | Dump a section's raw bytes |
| `strings -a BIN` | Printable strings (quick intel) |
| `gdb -q BIN` + `disassemble main` | Disassemble one function interactively |

The repo's `scripts/bin_info.sh BIN` runs several of these at once into `analysis/`.

## 4. Demonstration

Use the repo's own non-stripped sample (`samples/advanced_vuln`):

```bash
file samples/advanced_vuln
```

```text
samples/advanced_vuln: ELF 64-bit LSB executable, x86-64, ... dynamically linked, not stripped
```

`LSB` = little-endian; `not stripped` = symbols kept (easy mode). Find the interesting function:

```bash
nm samples/advanced_vuln | grep -i secret
```

```text
0000000000401156 T secret_function
```

Now read `main` as assembly:

```bash
objdump -d -M intel samples/advanced_vuln | sed -n '/<main>:/,/ret/p' | head -20
```

```text
<main>:
  ...
  mov    edi, 0x...        ; 1st arg (rdi) = format string address
  call   printf
  mov    rdi, rax          ; set up argument in rdi
  call   vulnerable_function
  ...
  ret
```

What to notice:

- Arguments are loaded into `rdi`, `rsi`, … *before* each `call`.
- `call vulnerable_function` pushes the return address (the instruction after the call) onto the stack. When that function's `ret` runs, the CPU pops that address and jumps to it. **If you can overwrite the saved return address on the stack, you control where `ret` goes** — that is the entire idea of D.03.
- `secret_function` lives at `0x401156`. Remember that address; D.03 makes `ret` jump there.

## 5. Hands-on practice

Target: *the repo's own sample binaries only.*

1. Run `file` on `vulnerable_no_protection`, `with_pie`, and `advanced_vuln`; note arch, PIE, stripped.
2. `readelf -S` one of them; locate `.text`, `.data`, `.got`.
3. `nm advanced_vuln` and find `secret_function`'s address.
4. Disassemble `main` and `vulnerable_function` with `objdump -d -M intel`; trace where arguments are placed before each `call`.
5. In `gdb -q`, `break main`, `run`, and `info registers rdi rsi rsp rip` to see the live values.

## 6. Verification

- [ ] I can state a binary's arch and whether it's PIE/stripped from `file`.
- [ ] I located `.text` and the symbol table.
- [ ] I found a function's address with `nm`.
- [ ] I can point to the `call`/`ret` pair and explain the saved return address.

## 7. Check yourself

1. What are `.text`, `.data`, and `.got` for?
2. Which registers hold the first three integer arguments on Linux x86-64?
3. What exactly does `call` push onto the stack, and what does `ret` do with it?
4. Why is a *stripped* binary harder to analyse than a non-stripped one?

(Answers at the bottom.)

## 8. Ethics and safety note

Reading binaries is safe and defensive. Only analyse software you wrote, CTF binaries, or samples you're permitted to study (the repo's `samples/` qualify). Never reverse or redistribute commercial software you have no right to. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save your `file`/`readelf`/`nm` output and the annotated disassembly to `analysis/static/`. Commit:

```bash
git add -A && git commit -m "rev-eng: add D.01 (binary basics)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `nm` prints "no symbols" | Stripped binary | Use `objdump`/Ghidra; recover functions by analysis (D.02) |
| AT&T syntax confusing | objdump default | Add `-M intel` |
| `readelf` on non-ELF | Wrong file | Confirm with `file`; it may be a script/archive |
| gdb won't break at main (PIE) | PIE base randomised | Use pwndbg/gef, or `break *main` after `start` |

## Further reading

- "ELF Format" (man `elf`); the System V AMD64 ABI (calling convention); `scripts/bin_info.sh`; next: D.02.

## Answers

1. `.text` holds executable code; `.data` holds initialised writable variables; `.got` (Global Offset Table) holds resolved addresses of library functions.
2. `rdi`, `rsi`, `rdx`.
3. `call` pushes the return address (the next instruction after the call); `ret` pops it off the stack into `rip`, resuming there.
4. Stripping removes the symbol names, so you see raw addresses instead of `main`/`secret_function` and must reconstruct structure yourself.
