# 13-configs — Configuration

Machine-readable configuration consumed by the scripts in `11-scripts/`.

## `tools.manifest`

The list of tools the platform expects, read by `bootstrap.sh` (to install
them) and `lab-doctor.sh` (to check them). One tool per line, `#` for comments:

```
name|command-to-check|method|package|purpose
```

- **name** — label shown in reports
- **command-to-check** — binary that must be on `PATH` (or in `~/go/bin`)
- **method** — `apt`, `go`, or `manual`
- **package** — apt package name or `go install` path
- **purpose** — one short line

To add a tool: append a line here, then run `./11-scripts/bootstrap.sh --install`.
