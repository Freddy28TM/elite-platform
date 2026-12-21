---
title: Access Control and IDOR
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/02-Burp-Suite/01-burp-basics, 09-infrastructure/01-juice-shop-lab]
tools: [burpsuite, curl, jq]
lab-safe: yes
---


**Access control** is the server deciding, for every request, "is *this* user allowed to do *this*?" It has two halves:

- **Authentication**: who are you? (covered in lesson 06)
- **Authorization**: may you do this? (this lesson)

**Broken access control** is when the authorization check is weak or missing. The most common form is **IDOR** (Insecure Direct Object Reference): the object you want is named by a value in the request — `?id=42`, `/api/users/42`, a filename — and the server hands it over **without checking it belongs to you**.

Analogy: a cloakroom that gives you any coat whose ticket number you say, instead of the coat matching the ticket it gave *you*.

| Type | Example |
|------|---------|
| Horizontal | Reach another user's data at your own privilege level (their basket, their invoice) |
| Vertical | Reach a higher privilege (a normal user calling an admin API) |

## 2. Why it matters

- **Defender's view:** this is #1 on the OWASP Top 10. It cannot be fixed in the browser; every request must be checked server-side, against the logged-in identity, not against what the request claims.
- **Attacker's view:** no special payload is needed. You change a number or a path and see someone else's data. That is also why it is easy to do real harm by accident, so stop at proof.

## 3. Essential techniques

| Technique | What you do |
|-----------|-------------|
| Enumerate identifiers | Change `id`, `userId`, invoice numbers, GUIDs in the URL or body |
| Swap your token's scope | Keep your session, request another user's object |
| Force browse | Request admin paths directly (`/#/administration`) without the link |
| Method tampering | Try `PUT`/`DELETE` where only `GET` is offered |
| Compare two accounts | Log in as user A and user B; use A's session with B's identifiers |

## 4. Demonstration

*Illustrative. Reproduce it against your own Juice Shop and paste your real output into `Labs/`.* Juice Shop is deliberately vulnerable and yours alone, which is why this is legal.

**Basket IDOR.** Register two accounts and note the basket id each gets (seen in the API traffic in Burp's HTTP history as `/rest/basket/<id>`). Logged in as your first account, request the other basket's id:

```bash
# TOKEN is your own first account's bearer token, copied from Burp.
curl -s http://127.0.0.1:3000/rest/basket/2 \
  -H "Authorization: Bearer $TOKEN" | jq '.data.Products[].name'
```

```text
"Apple Juice (1000ml)"
"Banana Juice (1000ml)"
```

If basket 2 is not yours but its contents come back, the server checked only that you are *logged in*, not that the basket is *yours*. That one sentence is your finding.

**Force-browsed admin.** In the browser, go straight to `http://127.0.0.1:3000/#/administration`. If the page loads for a non-admin account, the admin area is protected only by hiding its link.

## 5. Hands-on practice

Against your Juice Shop:

1. Create two accounts. Using account A's session, read account B's basket. Record the request and response (redact tokens).
2. Find an endpoint that returns *your* data by id (an order, a review, feedback) and try a neighbouring id.
3. Force-browse to the administration and the score-board pages as a normal user.
4. For one finding, write the single sentence: "the server trusted ____ and should have checked ____."
5. **Detection pairing:** open `07-blue-team/01-logging-fundamentals.md`. What would the access log show during your basket test? Would it look different from normal use? (Hint: same user, many sequential object ids, some 200s that should be 403s.)

## 6. Verification

- [ ] I retrieved data belonging to an account I was not logged in as.
- [ ] I stopped at proof and did not alter or download the other account's data.
- [ ] I can name the missing server-side check in one sentence.
- [ ] I wrote what a detection rule could key on.

## 7. Check yourself

1. Why is hiding the admin link not access control?
2. What is the difference between horizontal and vertical access-control failure?
3. Why can this bug never be fixed with client-side JavaScript?
4. You can read another user's record but not change it. Is it still a finding?

## 8. Ethics and safety note

IDOR trivially exposes real people's data. On a real program: access **only** an object you control or a dedicated test account the program provided, stop the instant you confirm access is possible, redact everything, and never enumerate through live user data to "see how many". Doing so can itself be a crime and will get you banned. Everything in this lesson is safe **because the data in your local Juice Shop is fake and yours.**

## 9. Documentation

Save request/response pairs (tokens redacted) and your one-sentence findings to `Labs/03-access-control/`. Report format: `12-templates/bug-report.md`. Commit teaching notes only:

```bash
git add -A && git commit -m "bugbounty: complete C.03 lesson 01 (access control and IDOR)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Every other-id request gives 401 | Your token expired | Re-login, copy a fresh bearer token |
| Admin page redirects to login | This instance does gate it | Try an API call the page makes, not just the page |
| Can't find object ids | They're in API calls, not the URL bar | Read Burp HTTP history, not just the address bar |

## Further reading

- PortSwigger Web Security Academy: Access control
- OWASP Top 10 A01:2021, OWASP Authorization Cheat Sheet

## Answers

1. The data is still served if you request it directly; hiding a link changes only what you *see*, not what the server *allows*.
2. Horizontal reaches another user at the same privilege; vertical reaches a higher privilege.
3. The browser runs on the attacker's machine; they can change or ignore any check it makes. Only the server is outside their control.
4. Yes. Unauthorised read of another user's data is an impact on its own (confidentiality).
