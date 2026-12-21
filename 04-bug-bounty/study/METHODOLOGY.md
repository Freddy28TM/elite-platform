# Bug Bounty Methodology — the end-to-end workflow

> The stages teach techniques; this is how they fit together on a real program.
> It turns "I know what XSS is" into "I found, proved, and reported a valid bug
> without breaking the rules." Keep it open beside `04-bug-bounty/README.md`
> (the workspace workflow) and `../notes/cheatsheet.md` (the payloads).

The whole loop in one line: **Authorize → Map → Understand → Probe → Validate →
Report → Repeat.** Never skip Authorize.

---

## 0. Authorize (before anything)

- Read the program's **policy end to end**: scope, out-of-scope, allowed
  testing, rate limits, automation/AI rules, disclosure terms, safe-harbor.
- Create the workspace and fill `SCOPE.md`
  (`../../11-scripts/new-target.sh <name> <url>`). **Go/no-go decision lives
  here.** If an asset isn't clearly in scope, it's out.
- Note the rules that change *how* you test: rate limit, forbidden endpoints
  (password reset, payments, PII), whether scanners/AI are allowed.

> If you only remember one thing: testing outside scope or against the rules is
> not bug bounty — it's an intrusion. See `01-docs/ETHICS-AND-LEGAL.md`.

---

## 1. Map the attack surface (Stage 05)

Breadth first — you can't test what you haven't found.

- **Passive first** (no packets to the target where possible): certificate
  transparency, `subfinder`/`amass` passive, `gau`/`waybackurls` for historical
  URLs, GitHub/Google dorking, ASN/IP ranges.
- **Active only if the policy allows:** resolve and probe hosts (`httpx`),
  port-scan in-scope ranges, content-discovery (`ffuf`) on each live host,
  screenshot everything (`gowitness`) to triage fast.
- **Output:** a list of live hosts, technologies, and interesting endpoints in
  the target's `recon/`. Prioritise: admin panels, APIs, upload features,
  auth flows, anything handling money or other users' data.

```bash
# passive, then live-host triage (respect scope & rate limits)
subfinder -d target.com -silent | httpx -silent -title -tech-detect -o live.txt
cat live.txt   # pick the juicy hosts to test by hand
```

---

## 2. Understand the application (Stages 01–02, 04)

Depth on the targets you picked. Scanners find *known* bugs; **logic bugs —
where the money is — only yield to understanding.**

- Walk the app as a normal user through Burp. Build the Site map.
- Map the **roles** (anonymous, user, admin) and the **objects** (accounts,
  orders, files) — IDOR and access-control bugs live at those intersections.
- Note every place the app **trusts input or identity**: IDs in URLs, hidden
  fields, client-side role checks, URLs it fetches server-side, redirects.
- For APIs: find the spec/GraphQL introspection; enumerate endpoints and
  parameters (Stage 04).

> Write the "trust sentence" for each interesting feature: *what does the server
> trust here, and does it verify it?* That list is your test plan.

---

## 3. Probe for vulnerabilities (Stage 03, 04, 09)

Now apply the classes, guided by your trust list — not a blind payload spray.

| If the app trusts… | Test for | Lesson |
|--------------------|----------|--------|
| an object ID / your identity | IDOR, broken access control | `03/01` |
| your input in a query | SQLi / NoSQLi / command injection | `03/02` |
| your input in a page | XSS (reflected/stored/DOM) | `03/03` |
| your request's origin | CSRF | `03/04` |
| a URL it fetches | SSRF | `03/05` |
| the auth/session flow | auth & session flaws | `03/06` |
| an API contract | mass assignment, BOLA, rate limits | `04/*` |

Work one class at a time per feature. Keep a running `notes.md` of what you
tried and what the app did — negative results matter for the next idea.

---

## 4. Validate impact (Stage 06)

A payload that "fires" isn't a report yet. Prove **real impact with the smallest
safe action.**

- Demonstrate, don't exploit: `console.log(document.domain)` for XSS, read *one*
  adjacent record for IDOR, a timing/`/etc/hostname` read for SSRF — never dump
  a database, pivot, or touch other real users.
- Confirm it's **reproducible** and **in scope**, and that it isn't self-inflicted
  (self-XSS, needing a compromised account, etc.).
- Capture evidence as you go: request/response, exact steps, screenshots. Store
  in the target's `findings/`/`evidence/` (local only).

> The validation bar: could a triager reproduce it from your notes, and is the
> impact something the business would actually care about?

---

## 5. Report (Stage 07)

One finding per file, written with `../../12-templates/bug-report.md`.

- **Title:** vuln + asset + impact in one line.
- **Summary:** the trust sentence — what was trusted, what should have happened.
- **Steps to reproduce:** numbered, exact, copy-pasteable. The single most
  important section.
- **Impact:** concrete business consequence, not "this is bad."
- **Remediation:** the specific fix (output-encode here, enforce object-level
  authz there, validate the fetched URL, etc.).
- **Evidence:** minimal, redacted, enough to prove it.

Submit through the **official channel only**. Be responsive to triage; don't
disclose publicly until the program allows it.

---

## 6. Repeat & review

- Log lessons in `00-progress/weekly/`. What worked, what the app taught you,
  what to try first next time.
- Move finished targets to `targets/02-old/`.
- Grow `../notes/cheatsheet.md` and `11-methodology`-style technique notes as you
  learn — your personal methodology beats any generic checklist over time.

---

## Mindset reminders

- **Breadth finds targets; depth finds bugs.** Recon widely, then go deep on a few.
- **Logic over payloads.** The best bugs are access-control and business-logic
  flaws no scanner understands.
- **Smallest proof that shows impact.** You're demonstrating risk, not causing it.
- **Scope and rules are absolute.** When unsure, ask the program or stop.
- **Document as you go.** A bug you can't reproduce in writing is not a report.
