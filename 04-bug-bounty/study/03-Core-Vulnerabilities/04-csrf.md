---
title: Cross-Site Request Forgery (CSRF)
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/03-xss]
tools: [burpsuite, a web browser]
lab-safe: yes
---

# Lesson 04: Cross-Site Request Forgery (CSRF)

> After this lesson you can spot a state-changing request that relies only on the browser's automatic cookie, build a harmless proof page in your own lab, and name the token-based fix.

## 1. Concept

Browsers attach a site's cookies to **every** request to that site, including requests triggered by a *different* site. **CSRF** abuses this: an attacker's page silently makes your browser send a real, state-changing request to a site where you are logged in. The server sees your valid cookie and performs the action as you.

Analogy: someone mails a letter in your pre-stamped, pre-addressed envelope. The post office (server) sees your return address and trusts it.

For CSRF to work, the action must (1) change state, (2) rely only on cookies the browser sends automatically, and (3) have predictable parameters. The fix breaks (2): require an unguessable **anti-CSRF token** the attacker's page cannot know, and/or `SameSite` cookies.

## 2. Why it matters

- **Defender's view:** change-password, change-email, and fund-transfer are the classic targets. Per-request CSRF tokens plus `SameSite=Lax/Strict` cookies close it.
- **Attacker's view:** no need to steal anything; you make the victim's own browser act. Impact depends on what the forged action does.

## 3. Essential techniques

| Step | What you do |
|------|-------------|
| Find a state change | A POST that updates something (email, password, settings) |
| Check the defence | Remove or alter the CSRF token / custom header and replay in Burp. Does it still work? |
| Check cookie flags | Is the session cookie `SameSite=None`? (needed for cross-site sending) |
| Build the proof | A tiny HTML page that auto-submits the same request |
| Confirm | Load your page while logged in; see the action happen |

## 4. Demonstration

*Illustrative; use your own Juice Shop or a deliberately CSRF-vulnerable lab such as DVWA.* Burp can generate a proof: right-click a state-changing request, **Engagement tools > Generate CSRF PoC**. The result is a page like:

```html
<!-- Local lab only. Served from a different origin than the target. -->
<html><body>
  <form action="http://127.0.0.1:3000/api/Users/42" method="POST">
    <input type="hidden" name="email" value="attacker@evil.test">
  </form>
  <script>document.forms[0].submit()</script>
</body></html>
```

If loading this (from a `file://` page or a second local server) while logged in changes the account's email, the endpoint had no CSRF protection. Finding sentence: *the server trusted that a request carrying the session cookie was intended by the user, and should have required an anti-CSRF token.*

Modern apps that send a bearer token in an `Authorization` header (like much of Juice Shop's API) are **not** classically CSRF-vulnerable, because that header is not sent automatically cross-site. Noticing *why* a target is or isn't vulnerable is the real skill here.

## 5. Hands-on practice

1. In Burp, find a state-changing request. Identify whether it authenticates by cookie or by an `Authorization` header.
2. Replay it with the CSRF token or custom header removed. Record whether it still succeeds.
3. For a cookie-authenticated action, generate a CSRF PoC and trigger it from a different origin in your lab.
4. Write whether the target is CSRF-vulnerable and *why* (cookie vs header, token present, SameSite flag).
5. **Detection pairing:** read `07-blue-team/01-logging-fundamentals.md`. A forged request looks legitimate (right user, right cookie). What request field most often betrays CSRF, and why is detection inherently weak here?

## 6. Verification

- [ ] I identified how a state-changing request authenticates.
- [ ] I tested whether removing the token/header still works.
- [ ] I can explain why a bearer-token API resists classic CSRF.

## 7. Check yourself

1. What three conditions must hold for CSRF to work?
2. Why does `SameSite=Lax` stop most CSRF?
3. Why is an API using an `Authorization: Bearer` header not classically CSRF-prone?
4. Why is CSRF hard to detect from server logs?

## 8. Ethics and safety note

A CSRF PoC performs a real action as the victim. Test only with your own accounts in your own lab. On a real program, demonstrate with your own test account and a benign change (and note that the token was missing) rather than targeting another user. Never host a live CSRF page where real users could load it.

## 9. Documentation

Save the request, the token/header test result, and your PoC to `Labs/03-csrf/`. Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.03 lesson 04 (csrf)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| PoC does nothing | Action uses a header token, not a cookie | Not CSRF; document why |
| Request rejected | CSRF token required | Good — that's the defence working; note it |
| Cookie not sent cross-site | `SameSite` is Lax/Strict | Note the flag; classic CSRF unlikely |

## Further reading

- PortSwigger Academy: CSRF
- OWASP CSRF Prevention Cheat Sheet, SameSite cookie documentation

## Answers

1. A state-changing action, authentication by auto-sent credentials (cookies), and predictable parameters with no unguessable token.
2. The browser withholds the cookie on most cross-site requests, so the forged request arrives unauthenticated.
3. That header is not attached automatically by the browser on cross-site requests; the attacker's page cannot set it to the victim's token.
4. The forged request is indistinguishable from a genuine one at the server; the `Referer`/`Origin` header is the main (and spoofable/absent) hint.
