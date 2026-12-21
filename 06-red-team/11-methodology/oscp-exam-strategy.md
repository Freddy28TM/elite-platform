# OSCP Exam Strategy

> Read this a week before the exam, and again the morning of. The exam tests
> methodology and stamina as much as skill. A calm operator with a checklist
> beats a panicked expert.

---

## The format (know it cold)

- **23 hours 45 minutes** of hands-on testing, then **24 hours** to submit the report.
- **100 points total; 70 to pass.**
- Typical layout (confirm against the current official exam guide — it changes):
  - **Active Directory set: 40 points** — a connected domain (e.g. 2 clients + 1 DC). Scored as a chain; partial credit for documented intermediate steps.
  - **3 standalone machines: 60 points** (commonly 20 each: 10 local + 10 proof/root).
- **Bonus points:** historically awarded for completing the PEN-200 course exercises + lab report submitted beforehand. Check whether this still applies for your exam.

**Do the math:** the AD set (40) + two standalone (40) = 80 > 70. Or three standalone (60) + 10 on AD. Plan the fastest route to 70, then push for more.

---

## The Metasploit rule (do not fail on a technicality)

- Metasploit **exploit modules / Meterpreter / post modules: ONE machine only**, your choice.
- **Allowed everywhere:** `msfvenom`, multi/handler, auxiliary scanners, `searchsploit`, manual scripts, `nmap`, Burp, chisel/ligolo, impacket, etc.
- **Save your MSF "token" wisely** — usually for whichever single box is most painful manually.
- Re-read the *current* official exam guide's restricted-tools list before the exam. Banned: commercial tools (Cobalt Strike, Core Impact), automated exploitation frameworks beyond the MSF allowance, and mass/auto exploitation (`autorecon` is fine; spray-and-pray exploit tools are not).

---

## Time plan (a sane default)

| Block | Hours | What |
|------|------|------|
| Setup | 0:00–0:20 | Connect VPN, confirm scope, start notes + screenshots, kick off scans on all targets |
| First pass | 0:20–4:00 | Enumerate every target; grab the easiest foothold on each |
| AD set | 4:00–9:00 | Work the domain chain while it's fresh (it's 40 points) |
| Standalones | 9:00–16:00 | Root the standalones; take a real break between boxes |
| Sleep | ~6 hours | **Sleep.** A tired brain misses the obvious. 70 points secured > an all-nighter |
| Cleanup pass | last 3–4h | Re-check anything at partial; verify every proof + screenshot |
| Buffer | last 1h | Confirm you have enough points and complete evidence; stop |

**Golden rule:** if stuck >1.5–2h on one box, **rotate**. Fresh eyes on a different target almost always beats grinding.

---

## Evidence discipline (you lose points without it)

For **every** step that earns points, capture in your notes *as you go*:

- The **command** you ran and its **output** (copy text; screenshots for proof files).
- A screenshot showing `local.txt`/`proof.txt` **and** `ipconfig`/`ip a` + `whoami`/`id` **in the same frame**.
- Enough detail that a stranger could reproduce it. No repro = no points.
- Keep notes in `12-labs/<exam>/` structure; never trust memory for the report.

Proof file locations: Linux `~/local.txt`, `/root/proof.txt`; Windows `C:\Users\<user>\Desktop\local.txt`, `C:\Users\Administrator\Desktop\proof.txt`.

---

## Per-target flow (same as `master-checklist.md`)

1. Full TCP scan (`nmap -p-`), then `-sCV` on open ports; UDP top ports in background.
2. Enumerate **every** service deeply before exploiting (80% of the work).
3. Foothold → **stabilize the shell immediately** (03.04).
4. Enumerate for privesc (manual + linpeas/winPEAS), shortlist, escalate.
5. Grab proof, screenshot it correctly, update notes.
6. **For AD:** foothold one host → BloodHound → roast/credentials → lateral move → DCSync/DA. Document every intermediate credential (partial credit).

---

## Mindset / anti-panic

- **Panic is the real enemy.** When stuck: re-read your enumeration — you missed something. Check low-hanging fruit (default creds, anon access, public PoC). Then rotate.
- Trust the **checklist**, not adrenaline. Work the list top to bottom.
- Eat, hydrate, stand up every hour. Sleep when the plan says to.
- You only need **70**. Secure a passing total first; then be greedy.

---

## Common point-losers (avoid these)

- Rooting a box but **no usable screenshot/evidence** → 0 points for it.
- Using Metasploit on a **second** box → can fail the exam.
- Grinding one box for 6 hours instead of rotating.
- Skipping the AD set because it "looks hard" — it's 40 points and very checklist-able.
- Weak shell → can't run `sudo`/tools → stuck. Always stabilize first.
- Not reading the **current** exam guide; rules and layout shift between versions.

---

## The night before

- Lab environment, VPN config, notes template, and screenshot tool all tested.
- `master-checklist.md`, this file, and `14-templates/` open and ready.
- Wordlists unpacked, tools updated (`searchsploit -u`), linpeas/winPEAS staged.
- Sleep. Seriously.
