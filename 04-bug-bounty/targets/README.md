# targets — Real programme workspaces

> Nothing here authorizes testing. A target may be tested **only** while its
> own `SCOPE.md` says so, and only within the hosts and rules that file records.

Layout:

```
01-active/<name>/     programmes you are working now
03-crypto-wallet/<name>/
  SCOPE.md            scope, rules, required headers — written before any traffic
  notes.md            working notes
  findings/           drafted reports
  recon/  scans/      tool output (gitignored)
```

Create a workspace with `../../11-scripts/new-target.sh <name>`. Recon, scan,
and evidence folders are gitignored so raw target data never enters version
control. Where a programme forbids automation or AI tools, that rule is binding
and overrides any script in this repo.
