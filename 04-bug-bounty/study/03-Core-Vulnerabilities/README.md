# Stage 3: Core Web Vulnerabilities

Track C.03 of `01-docs/CURRICULUM.md`. The vulnerability classes you will meet most often, each practised on **your own OWASP Juice Shop** (`09-infrastructure/01-juice-shop-lab.md`), never on a real program until Stage 8.

**Before you start:** Stages 0 to 2 (foundations, HTTP, Burp), and the one rule in `01-docs/ETHICS-AND-LEGAL.md`.

| # | Lesson | Class | Detection pair |
|---|--------|-------|----------------|
| 01 | [Access control and IDOR](01-access-control-and-idor.md) | Broken access control | `07-blue-team/01-logging-fundamentals.md` |
| 02 | [Injection: SQL and command](02-injection-sqli.md) | Injection | `07-blue-team/02-network-detection.md` |
| 03 | [Cross-site scripting](03-xss.md) | XSS | `07-blue-team/06-detection-engineering.md` |
| 04 | [CSRF](04-csrf.md) | Cross-site request forgery | `07-blue-team/01-logging-fundamentals.md` |
| 05 | [SSRF](05-ssrf.md) | Server-side request forgery | `07-blue-team/02-network-detection.md` |
| 06 | [Authentication and session flaws](06-authentication-flaws.md) | Identification and auth failures | `07-blue-team/03-host-monitoring.md` |

## How to work through this stage

1. Start Juice Shop bound to `127.0.0.1` only (see the infra lab). Confirm with `ss -tln | grep 3000`.
2. Route your browser through Burp (Stage 2) and set the Target scope to `127.0.0.1:3000`.
3. For each lesson: read the concept, reproduce the finding, then **read the matching detection lesson** and decide what log or rule would have caught you.
4. Save evidence to `Labs/` (local only; never commit Juice Shop session tokens).

## The mindset

Every one of these bugs is the same question in different clothes: **"the server trusted something it should have checked."** For each finding, write one sentence naming what the server trusted (a URL parameter, your input, your identity, your request's origin) and what it should have done instead. That sentence is the core of a good report.

## OWASP mapping

These six map to the OWASP Top 10 (2021): A01 Broken Access Control, A03 Injection, A07 Identification and Authentication Failures, and (SSRF) A10. XSS sits inside A03. The Top 10 list changes; check owasp.org for the current edition.
