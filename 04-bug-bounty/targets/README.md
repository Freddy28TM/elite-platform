# targets

One folder per real target, created with `./11-scripts/new-target.sh <name> <policy-url>`.

| Folder | Meaning |
|--------|---------|
| `01-active/<name>/` | Targets you are working on. Needs `SCOPE.md`. |
| `02-old/<name>/` | Finished targets. |
| `03-crypto-wallet/<name>/` | Specialized (web3 and wallet) targets. |

Contents of `01-active/<name>/` and `02-old/<name>/` are ignored by git (they come from real targets and may be confidential). Only this README and scope notes for public programs that were committed before the rule stay tracked.

See `04-bug-bounty/README.md` for the full workflow and `01-docs/ETHICS-AND-LEGAL.md` for the rules.
