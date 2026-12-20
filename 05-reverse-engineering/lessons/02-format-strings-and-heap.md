---
title: Format Strings and Heap Exploitation Basics
status: draft
level: advanced
time: 150 min
created: 2026-12-20
prerequisites: [05-reverse-engineering/lessons/01-protections-and-mitigations]
tools: [gdb, pwntools, radare2]
lab-safe: yes
---

# Module D.06: Format Strings and Heap Exploitation Basics

> After this lesson you can recognise a format-string bug and a basic heap bug, explain the primitive each gives, and demonstrate the read primitive in your own lab.

## 1. Concept

**Format-string bug:** a program passes *your* input as the format argument, e.g. `printf(user_input)` instead of `printf("%s", user_input)`. Now your `%` specifiers are interpreted: `%p` leaks stack values (a **read** primitive, great for defeating ASLR/canary), and `%n` *writes* the number of bytes printed to an address (a **write** primitive).

**Heap bugs** come from misuse of `malloc`/`free`: **use-after-free** (using a pointer after freeing it), **double-free** (freeing twice), and heap overflow (writing past an allocation into heap metadata). The modern heap (glibc ptmalloc) keeps freed chunks on **bins** (free lists); corrupting that bookkeeping can eventually yield an arbitrary write.

## 2. Why it matters

- **Defender's view:** `-Wformat -Wformat-security` catches format bugs at compile time; never pass user data as a format string. Hardened allocators and up-to-date glibc blunt many heap techniques.
- **Attacker's view (lab):** a format bug is often the *leak* that makes everything else possible; heap bugs are the modern frontier because the stack is so well defended.

## 3. Essential techniques

| Bug | Primitive | Confirm with |
|-----|-----------|--------------|
| Format string | Read (`%p`,`%s`) / write (`%n`) | Input `%p %p %p` and see stack values printed |
| Use-after-free | Dangling pointer reuse | Free, reallocate same size, observe stale data |
| Double-free | Corrupt free list | Detected by glibc as `double free or corruption` |
| Heap overflow | Overwrite adjacent chunk/metadata | Overflow one chunk into the next |

## 4. Demonstration

*Your own vulnerable binary only.* The format-string read primitive is the safest to show. A tiny vulnerable program:

```c
/* fmt.c — compile: gcc -fno-stack-protector -no-pie fmt.c -o fmt */
#include <stdio.h>
int main(void){ char b[128]; fgets(b,sizeof b,stdin); printf(b); puts(""); return 0; }
```

```bash
printf '%%p %%p %%p %%p\n' | ./fmt
```

```text
# illustrative: real stack values, proving printf interpreted your specifiers
0x7ffe... 0x64 0x1 0x7f2a...
```

Those leaked pointers can reveal a libc or stack address — exactly the leak D.04 said you need against ASLR. The repo's `exploits/format-string/leak_stack.py` automates this with pwntools:

```python
from pwn import *
io = process('./fmt')
io.sendline(b'%p ' * 10)
print(io.recvline())   # parse the leaked addresses
```

For the heap, the `practice/ctf/how2heap_README.md` points at the canonical how2heap exercises; work those on a glibc you control, reading glibc's own free-list logic in GDB.

**Do not run `%n` write payloads against anything but a throwaway binary** — they corrupt memory by design.

## 5. Hands-on practice

1. Compile `fmt.c` and confirm the read primitive with `%p` specifiers.
2. Use positional specifiers (`%7$p`) to pin which stack slot holds a known value.
3. Adapt `exploits/format-string/leak_stack.py` to print 10 leaked values via pwntools.
4. Read `practice/ctf/how2heap_README.md` and reproduce one use-after-free demo on your own build.
5. Explain which primitive (read/write) each bug gives and how it chains with D.04/D.05.

## 6. Verification

- [ ] I demonstrated a format-string read primitive.
- [ ] I identified a specific stack slot with a positional specifier.
- [ ] I reproduced one heap demo on a binary I built.
- [ ] I can state the primitive each bug yields.

## 7. Check yourself

1. What is the exact coding mistake behind a format-string bug?
2. What does `%n` do, and why is it dangerous?
3. What is use-after-free, in one sentence?
4. Why are format-string leaks so useful against ASLR and canaries?

## 8. Ethics and safety note

Write primitives (`%n`), double-frees, and heap corruption crash and corrupt processes by design. Run them only on disposable binaries you compiled, in your lab. Never point these at software you do not own; the goal is to understand the bug classes and their fixes.

## 9. Documentation

Save your leak scripts and notes to `exploits/format-string/` and `exploits/heap/` (local). Commit:

```bash
git add -A && git commit -m "rev-eng: complete D.06 (format strings and heap)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `%p` prints literally | Compiler used `printf("%s",...)` or hardening | Use the vulnerable `fmt.c` above |
| Heap demo behaves differently | glibc version differs | how2heap is version-specific; match the glibc |
| pwntools import fails | venv not active | `source venv/bin/activate` |

## Further reading

- shellphish how2heap; the glibc malloc internals; pwntools format-string helpers (`fmtstr_payload`)

## Answers

1. User-controlled data is passed as the format string itself (e.g. `printf(user)`), so its `%` specifiers are interpreted.
2. It writes the count of bytes printed so far to a pointed-at address, giving an arbitrary write that corrupts memory.
3. Using a pointer to memory that has already been freed (and possibly reallocated for something else).
4. `%p` reads live runtime values (addresses) off the stack, supplying the leak needed to defeat randomisation and read a canary.
