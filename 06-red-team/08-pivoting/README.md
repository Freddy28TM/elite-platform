# 06-red-team/08-pivoting — Pivoting and tunneling

Real networks are segmented: your foothold can reach machines you can't. Pivoting
routes your traffic *through* a compromised host to attack those hidden subnets.
This track covers the concepts, SSH/proxychains, and the modern tools (chisel,
ligolo-ng).

| Lesson | Topic |
|--------|-------|
| 01 | Pivoting concepts (port forward vs SOCKS) |
| 02 | SSH tunneling and proxychains |
| 03 | chisel and ligolo-ng |

Only pivot through hosts you own or are authorized to test, within the lab
subnets. See [../../01-docs/ETHICS-AND-LEGAL.md](../../01-docs/ETHICS-AND-LEGAL.md).
