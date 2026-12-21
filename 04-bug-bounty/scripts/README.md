# 04-bug-bounty/scripts — Helper scripts

Small helpers for the bug-bounty workflow. Every script prints what it does and
is safe to re-run.

| Script | What it does |
|--------|--------------|
| `recon.sh` | Passive-first recon for one in-scope domain. **Refuses to run without a `SCOPE.md`** for the target. Output goes to that target's (gitignored) `recon/` folder. |
| `new-target.sh` | Create a target workspace (prefer the repo-wide `11-scripts/new-target.sh`). |
| `start-lab.sh` / `stop-lab.sh` / `status-lab.sh` | Start, stop, and inspect the local practice targets (Juice Shop, DVWA) in Docker. |

> `recon.sh` only checks that a scope file *exists*; it does not parse which
> hosts are in or out of scope. Read the target's `SCOPE.md` yourself, confirm
> automated testing is allowed, and pass only in-scope hosts. The lab scripts
> publish services on all interfaces — run them only on a trusted network.
