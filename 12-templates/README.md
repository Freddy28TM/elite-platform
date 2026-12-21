# 12-templates — Reusable document templates

Copy a template into place rather than starting any report or lesson from a
blank file. `{{PLACEHOLDERS}}` are filled in by hand, or by a script (the
`new-*` scripts in `11-scripts/` do this for you).

| Template | Used for | Filled by |
|----------|----------|-----------|
| `lesson.md` | A new course lesson (the 9-section structure from the style guide) | `11-scripts/new-lesson.sh` |
| `target-scope.md` | A real target's scope and rules, recorded before any traffic | `11-scripts/new-target.sh` |
| `engagement-checklist.md` | Step-by-step checklist for an authorized engagement | by hand |
| `bug-report.md` | A single vulnerability write-up for a programme | by hand |
| `lab-report.md` | Documenting a practice lab | by hand |
| `weekly-review.md` | Weekly progress review | by hand |

See [../01-docs/STYLE-GUIDE.md](../01-docs/STYLE-GUIDE.md) for how a finished
document should read.
