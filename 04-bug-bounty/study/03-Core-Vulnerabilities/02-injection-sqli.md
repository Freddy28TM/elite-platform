---
title: Injection: SQL and Command
status: draft
level: intermediate
time: 120 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/01-access-control-and-idor]
tools: [burpsuite, sqlmap, curl]
lab-safe: yes
---

# Lesson 02: Injection (SQL and Command)

> After this lesson you can recognise where user input reaches an interpreter, confirm SQL injection safely in your own lab, explain the one fix that actually works, and name what a detector would see.

## 1. Concept

**Injection** happens when input you control is mixed into a command that an interpreter runs — SQL, a shell, an LDAP query — and the interpreter cannot tell your *data* from its *instructions*. You send data; it executes it as code.

SQL example. The app builds:

```sql
SELECT * FROM Users WHERE email = '<your input>' AND password = '...';
```

If you type `' OR 1=1 --` as the email, the query becomes:

```sql
SELECT * FROM Users WHERE email = '' OR 1=1 -- ' AND password = '...';
```

`OR 1=1` is always true and `--` comments out the rest, so the password check vanishes. You logged in as the first user without a password.

The real cause is **string-building**. The fix is **parameterised queries** (prepared statements), where data is sent separately from the query text and can never become code. Escaping and blocklists are not reliable; parameterisation is.

## 2. Why it matters

- **Defender's view:** injection can read or destroy the whole database. One parameterised-query standard across the codebase removes the class, not just the instance.
- **Attacker's view:** high impact, but also high risk of real damage. On real targets you confirm with the gentlest possible probe and never run destructive or bulk-extraction payloads.

## 3. Essential techniques

| Step | What you do |
|------|-------------|
| Find input reaching a query | Login fields, search, `id` parameters, filters, sort columns |
| Break the query | Send a single `'` and look for a 500 error or changed behaviour |
| Confirm logic | `' OR 1=1 --` vs `' OR 1=2 --`: different results means injectable |
| Determine columns | `ORDER BY n` until it errors; then `UNION SELECT` with that many columns |
| Blind confirmation | Boolean (`AND 1=1` vs `AND 1=2`) or time (`' OR sleep(3) --`) when no output shows |

## 4. Demonstration

*Illustrative; reproduce on your own Juice Shop.* The classic Juice Shop login bypass, done in the browser's login form with Burp watching:

```text
Email:    ' OR true --
Password: (anything)
```

```text
HTTP/1.1 200 OK
{ "authentication": { "token": "eyJ...", "email": "admin@juice-sh.op" } }
```

You are logged in as the administrator without their password, because the email field was concatenated into the SQL. Your finding sentence: *the server trusted the email field as query text and should have used a parameterised query.*

**sqlmap**, pointed only at your own lab, automates confirmation and column discovery:

```bash
# Local Juice Shop only. --batch answers prompts; keep it gentle.
sqlmap -u "http://127.0.0.1:3000/rest/products/search?q=test" \
  --batch --level=2 --risk=1 --technique=BU
```

Read sqlmap's output as *evidence of injectability*, not a licence to extract data. On a real program, automated SQLi tools are often **forbidden** — check the scope (see `01-docs/ETHICS-AND-LEGAL.md`).

## 5. Hands-on practice

1. In the Juice Shop login, achieve the admin bypass with `' OR true --`. Capture the request and response (redact the token).
2. In the product search, send a single `'` and find the error that leaks the query or DBMS.
3. Use `ORDER BY` to count the columns the search returns, then try a `UNION SELECT` that returns a constant you choose.
4. Explain, in writing, why a prepared statement would have stopped all three.
5. **Detection pairing:** read `07-blue-team/02-network-detection.md`. Write a one-line idea for a rule that flags `' OR` or `UNION SELECT` in a query string, and say why that rule will also produce false positives.

## 6. Verification

- [ ] I bypassed login on my own Juice Shop with an injection payload.
- [ ] I triggered and read a database error from the search.
- [ ] I can explain why parameterised queries fix the root cause.
- [ ] I did not run destructive or bulk-dump payloads.

## 7. Check yourself

1. Why do escaping and blocklists fail where parameterisation succeeds?
2. What is "blind" SQL injection, and how do you confirm it with no visible output?
3. Why is `--` important in `' OR 1=1 --`?
4. Why might a program forbid sqlmap even though the bug is real?

## 8. Ethics and safety note

Injection payloads can delete tables (`'; DROP TABLE ...`), read every customer record, or run OS commands. Never run those against anything but your own lab. On a real target: the single-quote probe and a boolean test are usually the furthest you should go to prove it; stop there and report. Bulk extraction or any `DROP`/`DELETE`/`UPDATE` is off-limits and often criminal. Confirm whether automated tools are even allowed.

## 9. Documentation

Save probes and responses to `Labs/03-injection/` (no real data). Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.03 lesson 02 (injection)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `'` returns 200, no change | Input not in a query, or parameterised already | Try other fields; this one may be safe |
| Login bypass fails | Different comment syntax | Try `--`, `#`, or `-- -` depending on the DBMS |
| sqlmap finds nothing | Too gentle, or genuinely safe here | Raise `--level` slightly in the lab only; or move on |

## Further reading

- PortSwigger Academy: SQL injection
- OWASP SQL Injection Prevention Cheat Sheet

## Answers

1. A blocklist can always be bypassed with an encoding or syntax it did not anticipate; parameterisation removes the data-becomes-code path entirely.
2. The app runs the query but shows no result or error; you infer the answer from a true/false difference in behaviour or from a deliberate time delay.
3. It comments out the rest of the original query (the password check), so your always-true condition stands alone.
4. Automated tools send many noisy, sometimes risky requests that can degrade a production service or trip their safeguards.
