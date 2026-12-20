---
title: HTTP Fundamentals and Burp Suite
status: draft
level: beginner
time: 75 min
created: 2026-12-20
prerequisites: [01-recon/05-common-services]
tools: [burpsuite, curl, whatweb]
lab-safe: yes
---

# Lesson 02.01 — HTTP Fundamentals and Burp Suite

> After this lesson you can read an HTTP request/response, proxy your browser through Burp, and modify a request before it reaches a lab target.

## 1. Concept

**HTTP** is a request/response text protocol: your client sends a request (method, path, headers, optional body); the server sends a response (status code, headers, body). Everything in web hacking is manipulating that request.

**Burp Suite** sits between your browser and the server as an intercepting proxy, so you can read and edit every request/response. Mastering Burp is non-negotiable for web work.

Analogy: HTTP is a postcard exchange; Burp is you intercepting the postcard, reading it, and rewriting it before it's delivered.

New terms (→ `GLOSSARY.md`): **method (GET/POST)**, **status code**, **header**, **cookie/session**, **proxy**, **Repeater/Intruder**.

## 2. Why it matters

- **Defender's view:** understanding normal vs tampered requests is how WAFs and app logs flag attacks (odd methods, injection in parameters, path traversal).
- **Attacker's view:** every web vuln — SQLi, LFI, upload, cmdi — is delivered by editing a request. Burp Repeater is where you'll live.

## 3. Essential commands / components

| Thing | What it does |
|---------|--------------|
| `curl -i http://target/` | Request + show response headers |
| `curl -X POST -d 'a=1&b=2' http://target/login` | Send a POST body |
| `curl -H 'Cookie: PHPSESSID=...' http://target/` | Send a custom header/cookie |
| `whatweb http://target` | Fingerprint server/CMS/framework |
| Burp **Proxy → Intercept** | Pause requests to edit them |
| Burp **Repeater** | Resend/modify one request repeatedly |
| Burp **Intruder** | Automate many variations (fuzz/brute) |
| Burp **Target → Site map** | Tree of everything you've browsed |

**Key status codes:** 200 OK, 301/302 redirect, 401 auth required, 403 forbidden, 404 not found, 500 server error. A 403 on a known path is still a finding.

## 4. Demonstration

Point your browser's proxy at `127.0.0.1:8080`, launch Burp, and browse the lab app. With **Intercept on**, catch a login POST:

```text
POST /login HTTP/1.1
Host: 192.168.56.141
Content-Type: application/x-www-form-urlencoded
Cookie: PHPSESSID=abcd1234

username=admin&password=admin
```

Send it to **Repeater** (`Ctrl-R`), change `password=admin'` and resend:

```text
HTTP/1.1 500 Internal Server Error
...
You have an error in your SQL syntax ...
```

What to notice: a single quote broke the query → likely SQL injection (Lesson 03). The exact mechanics come later; the point now is *the workflow*: capture → send to Repeater → mutate → read the response.

Quick fingerprint without Burp:

```bash
whatweb http://192.168.56.141
curl -i http://192.168.56.141 | head -20
```

## 5. Hands-on practice

Target: *OWASP Juice Shop or DVWA on your lab, or a lab VM.*

1. Configure your browser to proxy through Burp (`127.0.0.1:8080`); install Burp's CA cert so HTTPS works.
2. Browse the app with Intercept **off** to populate the Site map.
3. Turn Intercept **on**, submit a form, read the raw request.
4. Send it to Repeater, change one parameter, resend, compare responses.
5. `curl -i` the homepage and `whatweb` it; note server/framework.

## 6. Verification

- [ ] My browser traffic shows up in Burp's Site map.
- [ ] I edited a request in Repeater and saw the response change.
- [ ] I can label the method, path, and three headers in a raw request.
- [ ] I fingerprinted the stack with `whatweb`.

## 7. Check yourself

1. What four parts make up an HTTP request?
2. What does a 403 vs a 404 tell you when discovering content?
3. What is Burp Repeater for, and how does it differ from Intruder?
4. Why must you install Burp's CA certificate?

(Answers at the bottom.)

## 8. Ethics and safety note

Proxying and tampering with requests is active testing. Only do it against apps you host in the lab or are authorized to test. Burp Intruder can hammer a server — never run it at a third party. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save notable requests/responses (Burp → save item) and your `whatweb` output to `12-labs/<box>/`. Commit:

```bash
git add -A && git commit -m "redteam: add web 02.01 (http and burp)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| HTTPS sites error in browser | Burp CA not trusted | Import `http://burp/cert` into the browser's trust store |
| No traffic in Burp | Proxy not set / wrong port | Set browser proxy to `127.0.0.1:8080`; check FoxyProxy |
| Intercept "stuck" | Intercept left on | Toggle it off, or Forward each request |
| `whatweb` hangs | Target slow/filtered | Add `-a 3`, or just use `curl -i` |

## Further reading

- PortSwigger Web Security Academy (free, excellent); MDN HTTP overview.

## Answers

1. Method, path (URL), headers, and an optional body.
2. 403 = it exists but you're forbidden (worth probing); 404 = not found (move on).
3. Repeater resends/edits a single request by hand; Intruder automates many payload variations against chosen positions.
4. So Burp can decrypt/re-sign HTTPS; without it the browser rejects Burp's intercepted TLS.
