# Bug Bounty — Study Course (Track C)

The web-and-API security course, from fundamentals to authorized live testing.
Track C of [`../../01-docs/CURRICULUM.md`](../../01-docs/CURRICULUM.md). Work the
stages in order; practise everything on your own OWASP Juice Shop
([`../../09-infrastructure/01-juice-shop-lab.md`](../../09-infrastructure/01-juice-shop-lab.md))
before any real program.

**Read first:** [`../../01-docs/ETHICS-AND-LEGAL.md`](../../01-docs/ETHICS-AND-LEGAL.md).
No real target is touched until its `SCOPE.md` is complete.

## Stages

| Stage | Module | Status |
|-------|--------|--------|
| 00 | [Project foundation & rules of engagement](00-Project-Foundation/) | ✅ |
| 01 | [Web foundations](01-Web-Foundations/) (how the web works, HTTP) | ✅ |
| 02 | [Burp Suite](02-Burp-Suite/) & manual testing | ✅ |
| 03 | [Core web vulnerabilities](03-Core-Vulnerabilities/) (IDOR, SQLi, XSS, CSRF, SSRF, auth) | ✅ |
| 04 | [APIs & modern applications](04-APIs-Modern-Applications/) (REST, GraphQL) | ✅ |
| 05 | [Reconnaissance](05-Reconnaissance/) & attack-surface mapping | ✅ |
| 06 | [Vulnerability validation](06-Vulnerability-Validation/) | ✅ |
| 07 | [Professional report writing](07-Report-Writing/) | ✅ |
| 08 | [Authorized live testing](08-Authorized-Live-Testing/) | ✅ |
| 09 | [Specialization tracks](09-Specializations/) (mobile, cloud, web3) | ✅ |
| 10 | [Advanced integration](10-Advanced-Integration/) & automation | ✅ |

Supporting references in this folder:

- [`METHODOLOGY.md`](METHODOLOGY.md) — the end-to-end hunting workflow that ties every stage together.
- [`../notes/cheatsheet.md`](../notes/cheatsheet.md) — quick payloads and commands per vulnerability class.

## How to use this course

1. **Read the stage**, then reproduce every technique on your local Juice Shop
   (bound to `127.0.0.1` only — confirm with `ss -tln | grep 3000`).
2. **Route through Burp** and keep notes/evidence in each module's `Labs/`
   folder (local only — never commit session tokens or real-target data).
3. **Pair every bug with its detection.** Each core-vuln lesson links a matching
   `07-blue-team/` lesson; read it and decide what log or rule would have caught
   you. Offense and defense are one skill here.
4. **Only after Stages 00–07** approach a real program — and only with a
   completed `SCOPE.md` (`../../11-scripts/new-target.sh <name> <url>`).

## The one idea behind every web bug

> **The server trusted something it should have checked** — a parameter, your
> input, your identity, your request's origin, a URL it fetched.

For every finding, write one sentence naming what was trusted and what the app
should have done instead. That sentence is the heart of a good report, and the
fastest way to understand a new vulnerability class.

## Environment

- **OS:** Parrot Security (or Kali/Debian).
- **Proxy:** Burp Suite (Community is enough to start).
- **Practice target:** OWASP Juice Shop, local only.
- **Primary external course:** PortSwigger Web Security Academy (free).
