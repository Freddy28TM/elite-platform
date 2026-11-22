# 00-progress

Where progress is tracked.

| File | What it is |
|------|-----------|
| `STATUS.md` | **Generated** by `./11-scripts/status.sh`. Do not edit by hand. |
| `weekly/` | One `weekly-review.md` per week (copy from `12-templates/weekly-review.md`). |
| `archive/` | Old manual status documents, kept for history. |

## Weekly routine (10 minutes, same time every week)

```bash
mkdir -p 00-progress/weekly
cp 12-templates/weekly-review.md 00-progress/weekly/$(date +%G-W%V).md
# fill it in, update marks in 01-docs/CURRICULUM.md, then:
./11-scripts/status.sh
git add -A && git commit -m "progress: weekly review $(date +%G-W%V)"
```

The status marks in `01-docs/CURRICULUM.md` are the single source of truth for what is done.
