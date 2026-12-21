---
title: Cross-Site Scripting (XSS)
status: draft
level: intermediate
time: 120 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/02-injection-sqli]
tools: [burpsuite, a web browser]
lab-safe: yes
---

# Lesson 03: Cross-Site Scripting (XSS)

> After this lesson you can find where a page reflects or stores your input unescaped, prove script execution harmlessly in your own lab, tell the three XSS types apart, and name the fix.

## 1. Concept

**XSS** is injection into a *web page* instead of a database: your input is placed into HTML that another user's browser then runs as **JavaScript in that user's session**. The browser trusts anything the page sends it, so your script runs with the victim's cookies and privileges.

| Type | Where the payload lives | Who it hits |
|------|-------------------------|-------------|
| **Reflected** | In the request (a URL parameter), echoed into the response | Whoever opens your crafted link |
| **Stored** | Saved by the app (a comment, a name, a review) and shown to others | Every viewer of that page |
| **DOM-based** | Client-side JavaScript writes input into the page | Whoever triggers that code path |

The fix is **context-aware output encoding** (HTML-encode on output so `<` becomes `&lt;`), plus a **Content-Security-Policy** as defence in depth. Input filtering alone is unreliable.

## 2. Why it matters

- **Defender's view:** stored XSS on a shared page can hijack every user who views it, including admins. Encoding at the point of output, chosen for the context (HTML, attribute, JS, URL), is the durable fix.
- **Attacker's view:** impact ranges from a popup to full account takeover (stealing session tokens, performing actions as the victim). To *prove* it, a harmless marker is enough — you never need to actually steal anything.

## 3. Essential techniques

| Step | What you do |
|------|-------------|
| Find reflection | Put a unique marker (`zzqq123`) in each field; search the response for it |
| Check the context | Is your marker inside HTML text, an attribute, a `<script>`, a URL? |
| Break out | Close the current context (`">`, `'`, `</script>`) then add your tag |
| Prove execution | `<script>alert(1)</script>` or, better, a non-blocking marker like `<img src=x onerror=console.log('xss-'+document.domain)>` |
| Find stored sinks | Anything other users see: usernames, comments, product reviews, support messages |

## 4. Demonstration

*Illustrative; reproduce on your own Juice Shop only.* A reflected probe in the search:

```text
http://127.0.0.1:3000/#/search?q=<img src=x onerror=alert(document.domain)>
```

If a dialog shows `127.0.0.1`, your input became live script in the page. Finding sentence: *the server (or client code) trusted the search term as HTML and should have encoded it on output.*

A **stored** test: set your account's or a product review's display name to:

```text
<img src=x onerror=console.log('stored-xss')>
```

Then open the page that lists it. If `stored-xss` appears in the browser console, the payload ran for a *viewer* of that page — which on a real app could be another user.

Use `console.log`, not cookie theft, as your proof. It demonstrates execution without touching anyone's data.

## 5. Hands-on practice

1. Find one reflected XSS in Juice Shop. Record the URL and the exact response fragment showing your unescaped input.
2. Find one stored XSS. Note which page shows it and who would normally view that page.
3. Identify the context of each (HTML text vs attribute vs script) and explain why the break-out you used fits it.
4. Write the fix for each: what should be encoded, and where.
5. **Detection pairing:** read `07-blue-team/06-detection-engineering.md`. XSS runs in the victim's browser, so server logs may not show the execution. What *would* a server or WAF see in the request, and why is that weaker evidence than for SQLi?

## 6. Verification

- [ ] I achieved both a reflected and a stored execution in my own lab.
- [ ] My proof was a harmless marker, not data theft.
- [ ] I named the output context and the correct encoding for each.

## 7. Check yourself

1. Why does stored XSS usually score higher than reflected?
2. Why is input filtering a weaker fix than output encoding?
3. What does a Content-Security-Policy add, and why is it "defence in depth" rather than the fix?
4. Why is `console.log` a better proof-of-concept than stealing a cookie?

## 8. Ethics and safety note

A working XSS can take over accounts. On a real program: prove it with `alert`/`console.log` or a harmless out-of-band callback, never with a payload that exfiltrates cookies or acts on real users. Do not post stored payloads where real users will trigger them; use a test account and remove the payload after. Self-XSS (tricking yourself) is not a vulnerability.

## 9. Documentation

Save the URL/field, the response fragment, and the context to `Labs/03-xss/`. Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.03 lesson 03 (xss)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Marker appears but `<` shows as `&lt;` | Output is already encoded here | Safe context; try another field |
| `alert` blocked | A CSP is present | Try `console.log`; note the CSP in your report |
| Framework strips tags | Angular/React auto-escapes | Look for `bypassSecurityTrust`, `innerHTML`, or raw-HTML sinks |

## Further reading

- PortSwigger Academy: Cross-site scripting
- OWASP XSS Prevention Cheat Sheet, Content Security Policy Cheat Sheet

## Answers

1. It hits every viewer of a page automatically, with no need to lure each victim to a crafted link.
2. Filters are bypassable with encodings or contexts the author did not foresee; correct output encoding neutralises the data in whatever context it lands.
3. CSP restricts where scripts may load/run, limiting damage if XSS slips through; it is a safety net, not a substitute for encoding.
4. It proves code execution in the page without accessing, moving, or exposing anyone's data.
