# Ethics, Law, and Lab Safety

Read this before you run a single scan. Everything in this project assumes you follow it.

> This is educational guidance, not legal advice. Laws differ by country. When in doubt, ask for written permission or do not proceed.

## 1. The principle: authorization

Hacking is only *ethical* when the owner of the system has **authorized** you, **in advance**, for **specific** activities. The difference between a security researcher and a criminal is permission, not skill.

You may test:

| Allowed | Examples |
|---------|----------|
| Systems you own | Your own VMs, your home lab, your own websites |
| Intentionally vulnerable practice targets | OWASP Juice Shop, DVWA, Metasploitable, HackTheBox/TryHackMe machines (follow their rules) |
| Bug bounty or vulnerability disclosure programs, **inside their written scope** | Public programs on HackerOne, Bugcrowd, Intigriti |
| Clients who signed a written agreement | Penetration test with a signed scope and rules of engagement |

You may **not** test: anything else. "It looked unprotected", "I was only curious", and "I would have reported it" are not permission.

## 2. Laws that apply

Unauthorized access is a crime in almost every country. A few examples (not exhaustive):

- Kenya: Computer Misuse and Cybercrimes Act, 2018
- United States: Computer Fraud and Abuse Act (CFAA)
- United Kingdom: Computer Misuse Act 1990
- European Union: national laws implementing the Budapest Convention

A program's *safe harbor* statement can protect you only if you stay inside its rules. Leaving scope voids the protection.

## 3. Rules of engagement for real targets

Do these in order, every time:

1. Open the program's **official policy page** (not a blog post or a screenshot).
2. Copy in-scope assets, out-of-scope assets, and every rule into a `SCOPE.md` (`./11-scripts/new-target.sh` creates it from `12-templates/target-scope.md`).
3. Answer the questions that change how you work:
   - Are **automated tools and scanners** allowed? Some programs forbid them.
   - Are **AI agents or AI-assisted tools** allowed? Some programs forbid them. Example: the Walt program notes in this repo say *"No AI agents allowed"*. That applies to AI tools generally, including chat assistants helping you test.
   - Is there a **rate limit** or a **required header** (for example `X-Bug-Bounty: <your-username>`)?
   - May you create test accounts? How many?
   - Which vulnerability classes are excluded (DoS, social engineering, physical)?
4. Make a **go / no-go** decision and write the reason down.
5. Only then send traffic. Start passive, then move to active testing only if the policy allows.

If a rule is unclear, ask the program through its official channel and wait for the answer.

## 4. While testing

- **Stay in scope.** If a redirect or a link leads to an out-of-scope host, stop.
- **Minimum necessary impact.** Prove the bug exists with the smallest action. Do not read, copy, or modify other people's data.
- **Stop at proof.** If you can see another user's data, record that it is possible (redact the details) and stop.
- **No denial of service.** Never flood, crash, or lock accounts.
- **No social engineering** of staff or users unless explicitly in scope.
- **Do not pivot** into internal systems you reach by accident. Report it and stop.
- **Rate-limit yourself.** Slow tools down. A scan that hurts a server is an attack.

## 5. Handling data

- Treat captured traffic (HAR files, packet captures, proxy history) as **secret**. It can contain session cookies and tokens.
- Redact personal data before saving or sharing anything.
- Delete data you no longer need once the report is closed.
- Never post a vulnerability publicly before the program allows disclosure.

## 6. Keeping this repository safe

This repository is **public**. The `.gitignore` is set up to keep real-target material local. Never commit:

| Never commit | Why |
|--------------|-----|
| Recon output from real targets (`subdomains`, `urls`, `live_hosts`) | It is a map of someone else's infrastructure |
| HAR files, pcaps, screenshots from real targets | Tokens, cookies, personal data |
| Findings or draft reports for open programs | Programs usually forbid disclosure before resolution |
| API keys, passwords, `.env` files | Obvious |
| Exploit code you did not write and cannot license | Copyright and liability |

`./11-scripts/lab-doctor.sh` scans tracked files for these. Run it before every push.

## 7. Lab safety

- Put vulnerable machines (Metasploitable, old Windows images) on a **host-only or internal network**, never bridged to your home LAN or the internet.
- Take a **snapshot** before each exercise so you can roll back.
- Analyze malware **only inside an isolated VM** with networking disabled. Never on your main system.
- Keep your host system and tools updated.
- Back up your notes. Do not back up secrets to public places.

## 8. Reporting a vulnerability

1. Write a clear, reproducible report (`12-templates/bug-report.md`).
2. Include impact in plain language, and a suggested fix.
3. Submit only through the official channel.
4. Be patient and polite. Duplicates and "not applicable" outcomes are normal and part of learning.

## 9. Self-check

Before you start any testing session, you should be able to answer **yes** to all of these:

- [ ] I own this system, or I have written permission.
- [ ] I have read the current policy and filled in `SCOPE.md`.
- [ ] I know whether automation and AI tools are allowed.
- [ ] I know my rate limit and any required headers.
- [ ] I know what I will do if I stumble on someone's personal data.
