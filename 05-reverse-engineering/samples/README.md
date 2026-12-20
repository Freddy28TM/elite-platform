# 05-reverse-engineering/samples — Vulnerable practice binaries

Small C programs, and the binaries compiled from them, built on purpose with and
without modern protections (NX, stack canary, ASLR/PIE). They are practice
targets for `../exploits/` and `../lessons/`.

Named by which protection they carry, e.g. `with_canary`, `with_nx`, `with_pie`,
`with_all`, `vulnerable_no_protection`. Each `.c` file is the source for the
binary beside it; rebuild with the flags noted in the lessons.

These are intentionally insecure programs for local study. They are harmless to
run in the lab but must never be exposed as a network service.
