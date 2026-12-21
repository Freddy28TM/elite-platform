# Building and Running a Realistic Mock Exam

> A mock exam only helps if it's *realistic*. Same box count, same clock, same
> rules, same evidence discipline. Treat it exactly like the real thing.

---

## 1. Pick the boxes

Build a set that mirrors the exam layout:

- **1 AD set** (a small domain: 1 DC + 1–2 members) — build in your lab, or use
  a platform set designed for it.
- **3 standalone machines** — a mix of Linux and Windows, varied difficulty.

**Good sources (OSCP-like):**
- **Proving Grounds Practice** (OffSec's own — closest to exam feel).
- **TJ_Null's "OSCP-like" HTB list** (community-maintained; search current version).
- Your own lab (Metasploitable, VulnHub images) for the standalones.

Don't look at any writeups for boxes you'll use. If you already rooted it, it
doesn't count as a mock.

---

## 2. Set the rules (enforce them on yourself)

- **Clock:** 23h45m hands-on. Set a real timer. Stop when it ends.
- **Metasploit:** exploit modules/Meterpreter on **one** machine only. msfvenom,
  multi/handler, auxiliary, searchsploit, manual scripts allowed everywhere.
- **No writeups, no hints, no asking anyone.** If you'd use a hint, you'd fail.
- **Evidence as you go** (this is half the exercise — see below).
- **Report window:** give yourself the 24h report phase too, at least once.

---

## 3. Evidence discipline (practice this like a skill)

For every point-earning step, capture in `12-labs/<mock-N>/`:

- Command + output (text).
- Proof screenshot: `local.txt`/`proof.txt` **with** `ip a`/`ipconfig` **and**
  `whoami`/`id` in the **same frame**.
- Reproducible steps. If you can't write them cleanly, you don't understand it.

Use `14-templates/box-notes.md` per target and
`15-mock-exams/mock-exam-report-template.md` for the run.

---

## 4. Suggested run timeline (mirror the real plan)

| Time | Action |
|------|--------|
| 0:00 | Confirm scope, start notes, launch full scans on all targets |
| 0:20 | First enumeration pass on every target |
| 2:00 | Start the AD set (40 pts — do it while fresh) |
| 7:00 | Rotate to standalones; break between boxes |
| 15:00| Sleep ~6h if you've secured a pass; else keep going but plan to sleep |
| 21:00| Cleanup pass: revisit partials, verify all evidence |
| 23:00| Confirm points + evidence; stop at 23:45 |
| +24h | Write and submit the report using the template |

**Rotation rule:** stuck >1.5–2h → switch boxes. Log *when* you got stuck and
*why* — that's the most useful data a mock produces.

---

## 5. After the run — the debrief (the real value)

Fill in `mock-exam-report-template.md`, then answer honestly:

1. **Score:** did you clear 70? Where did the points come from?
2. **Time:** which box ate the most time, and was that justified?
3. **Where you got stuck:** what did you *miss* in enumeration? (It's almost
   always enumeration.)
4. **Evidence gaps:** any box you rooted but couldn't cleanly document? Fix the
   habit, not just the box.
5. **New techniques:** add every one to `11-methodology/techniques-learned.md`.
6. **Methodology fixes:** update `master-checklist.md` with anything you skipped.

Two clean mocks at 70+ with complete reports = book the real exam.

---

## 6. Common mock findings (and the fix)

| Symptom | Root cause | Fix |
|--------|-----------|-----|
| Rooted but can't document | Didn't capture as you go | Screenshot/paste every step live |
| Ran out of time on one box | Didn't rotate | Enforce the 1.5–2h rotation rule |
| Missed an easy foothold | Shallow enumeration | Re-run the per-service checklist in full |
| Weak shell blocked progress | Didn't stabilize | Stabilize immediately (03.04) |
| Panicked | No plan | Work the checklist, not adrenaline |
