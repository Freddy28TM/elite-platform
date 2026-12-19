---
title: Authentication and Session Flaws
status: draft
level: intermediate
time: 110 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/05-ssrf]
tools: [burpsuite, curl]
lab-safe: yes
---

# Lesson 06: Authentication and Session Flaws

> After this lesson you can test a login and session system for the common weaknesses, prove one safely in your own lab, and name the fix for each.

## 1. Concept

**Authentication** proves who you are; **session management** remembers it after login. Failures here (OWASP A07) let an attacker become another user. The weak points cluster in a few places:

| Area | Typical flaw |
|------|--------------|
| Credentials | No rate limit, so passwords can be guessed; weak password policy |
| Account recovery | Guessable reset tokens, security questions, user enumeration |
| Session tokens | Predictable or long-lived; not rotated after login; sent over HTTP |
| Logout / expiry | Token still valid after logout or indefinitely |
| User enumeration | Login/reset reveals whether an email exists (different message or timing) |
| Multi-factor | Can be skipped, brute-forced, or reused |

The fixes: rate limiting and lockout, strong unpredictable tokens, rotation on login, short expiry, `HttpOnly`/`Secure`/`SameSite` cookies, and identical responses whether or not an account exists.

## 2. Why it matters

- **Defender's view:** broken auth undermines every other control, because the attacker simply *is* the user. These are cheap to get wrong and cheap to fix.
- **Attacker's view:** often the fastest route to account takeover and the one most programs pay well for. But credential testing is high-risk and tightly scoped — read the rules first.

## 3. Essential techniques

| Test | How |
|------|-----|
| Rate limiting | Replay a wrong-password login many times (Burp Intruder, lab only); is there a lockout or delay? |
| User enumeration | Compare responses/timing for a known vs unknown email on login and password-reset |
| Token quality | Collect several session tokens; are they random, or sequential/structured? |
| Session fixation | Does the token change after login? It should |
| Logout | Capture a token, log out, replay the token — still accepted? |
| Cookie flags | Inspect for `HttpOnly`, `Secure`, `SameSite` |

## 4. Demonstration

*Illustrative; your own Juice Shop only.* Inspect the session cookie flags with a request in Burp, or:

```bash
curl -s -i -X POST http://127.0.0.1:3000/rest/user/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"test@test.test","password":"wrong"}' | grep -i '^set-cookie\|^HTTP'
```

```text
HTTP/1.1 401 Unauthorized
```

Repeat the wrong-password request in a short loop (lab only) and watch for *any* slowing, lockout, or CAPTCHA. If 50 attempts in a few seconds all return a clean 401 with no delay, there is **no brute-force protection**. Finding sentence: *the server trusted that repeated failed logins were legitimate and should have rate-limited or locked the account.*

For user enumeration, compare the password-reset response for an email you know exists versus a random one. A different message ("no such user" vs "email sent") leaks which accounts are real.

## 5. Hands-on practice

1. Inspect the Juice Shop session token: capture several and judge whether they look random.
2. Test for a login rate limit with a bounded loop (stop at ~50; lab only). Record the behaviour.
3. Test for user enumeration on login and on password reset.
4. Capture a token, log out, and replay it. Note whether it is invalidated.
5. **Detection pairing:** read `07-blue-team/03-host-monitoring.md`. Many failed logins from one source is the signal here. Write what the auth log should record and what threshold would alert without flooding on normal typos.

## 6. Verification

- [ ] I assessed token randomness and cookie flags.
- [ ] I tested rate limiting with a bounded, lab-only loop.
- [ ] I checked for user enumeration and post-logout token validity.
- [ ] I can state the fix for each flaw I found.

## 7. Check yourself

1. Why should a session token change after login (fixation)?
2. Why is an identical response for known and unknown emails important?
3. What do `HttpOnly` and `Secure` each protect against?
4. Why is credential brute-forcing dangerous to do on a real program?

## 8. Ethics and safety note

Brute-forcing and credential testing can lock out real users and are explicitly **out of scope** on many programs — some forbid any automated login testing, and password spraying against real accounts is illegal. Do high-volume login testing only against your own lab. On a real target, prove the *absence of a control* with a small, bounded number of attempts against your own account, then stop and report. Never test credentials you did not create.

## 9. Documentation

Save token samples (redacted), the rate-limit result, and enumeration evidence to `Labs/03-auth/`. Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.03 lesson 06 (authentication and session)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Lockout hit immediately | A control exists (good) | Document it as present; stop testing |
| Tokens look random but short | May still be fine | Note length/entropy; don't claim a bug without evidence |
| Reset always says "email sent" | No enumeration here | Good design; record the negative result |

## Further reading

- PortSwigger Academy: Authentication
- OWASP Authentication and Session Management Cheat Sheets

## Answers

1. So a token an attacker planted before login cannot become a valid authenticated session afterwards.
2. Differing responses let an attacker build a list of valid accounts to target.
3. `HttpOnly` stops JavaScript (e.g. via XSS) from reading the cookie; `Secure` stops it being sent over plain HTTP.
4. It can lock out or disrupt real users, degrade the service, and is frequently illegal and out of scope.
