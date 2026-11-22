---
title: HTTP and TLS
status: draft
level: beginner
time: 75 min
created: 2026-11-22
prerequisites: [03-networking/01-how-networks-work, 03-networking/03-dns]
tools: [curl, openssl, python3]
lab-safe: yes
---

# HTTP and TLS

> After this lesson you can read an HTTP request and response, explain status codes and headers, and inspect a TLS certificate. This is the foundation of all web testing.

## 1. Concept

**HTTP** is how browsers and servers talk. It is plain text: the client sends a **request**, the server sends a **response**.

A request:

```http
GET /index.html HTTP/1.1
Host: example.com
User-Agent: curl/8.5
```

A response:

```http
HTTP/1.1 200 OK
Content-Type: text/html
Set-Cookie: session=abc123; HttpOnly; Secure

<html>...</html>
```

Parts to know:

| Part | Meaning |
|------|---------|
| Method | `GET` read, `POST` send data, `PUT`/`PATCH` change, `DELETE` remove, `HEAD` headers only |
| Path and query | `/search?q=cat` is path `/search`, parameter `q` |
| Status code | `2xx` success, `3xx` redirect, `4xx` client error, `5xx` server error |
| Headers | Metadata: `Host`, `Cookie`, `Content-Type`, `Authorization` |
| Body | The data itself |

Common status codes: `200` OK, `301`/`302` redirect, `400` bad request, `401` not authenticated, `403` forbidden, `404` not found, `500` server error.

HTTP is **stateless**: the server forgets you between requests. **Cookies** carry a session identifier so it can remember you.

**TLS** (the "S" in HTTPS) wraps HTTP in encryption and proves the server's identity with a **certificate**: signed by a trusted **certificate authority (CA)**, naming the domain, valid between two dates. TLS protects against eavesdropping and tampering. It does **not** make the application itself secure.

## 2. Why it matters

- **Defender's view:** security headers (`Strict-Transport-Security`, `Content-Security-Policy`), cookie flags (`HttpOnly`, `Secure`, `SameSite`), and valid certificates are your first line of web defense.
- **Attacker's view:** every web bug is a request that does something the developer did not expect. If you can read and modify requests, you can test for XSS, SQL injection, IDOR, and broken access control. Certificates also leak subdomains through certificate transparency logs.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `curl URL` | Fetch a page |
| `curl -I URL` | Headers only (a `HEAD` request) |
| `curl -v URL` | Show the full request and response, including TLS |
| `curl -s -o /dev/null -w '%{http_code}\n' URL` | Print only the status code |
| `curl -X POST -d 'a=1' URL` | Send a POST with data |
| `openssl s_client -connect HOST:443 -servername HOST` | Open a TLS connection and show the certificate |
| `openssl x509 -noout -subject -issuer -dates` | Print key certificate fields (reads from stdin) |

## 4. Demonstration

**Part A. A private server on your own machine (real output).** You control both sides, so it is completely safe.

Terminal 1:

```bash
cd /tmp && python3 -m http.server 8765 --bind 127.0.0.1
```

Terminal 2:

```bash
curl -I http://127.0.0.1:8765/
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8765/nope
```

```text
HTTP/1.0 200 OK
Server: SimpleHTTP/0.6 Python/3.13.18
Date: Sun, 22 Nov 2026 10:21:31 GMT
Content-type: text/html; charset=utf-8
Content-Length: 3053

404
```

Back in terminal 1, the server logged both requests:

```text
127.0.0.1 - - [22/Nov/2026 13:21:31] "HEAD / HTTP/1.1" 200 -
127.0.0.1 - - [22/Nov/2026 13:21:31] code 404, message File not found
127.0.0.1 - - [22/Nov/2026 13:21:31] "GET /nope HTTP/1.1" 404 -
```

You have now seen both sides: the **client's request** (`GET /nope`) and the **server's view** (a 404). Stop the server with `Ctrl+C`. `--bind 127.0.0.1` keeps it off your network.

**Part B. A real HTTPS site (illustrative).** Use `example.com`, which exists for documentation.

```bash
curl -sv https://example.com -o /dev/null 2>&1 | grep -E '^(\*   Trying|\* SSL connection|\* Server certificate|> |< )' | head -20
```

Look for: the TLS version, the certificate `subject` and `issuer`, your request lines (`>`), and the response lines (`<`).

**Part C. Inspect a certificate (illustrative).**

```bash
openssl s_client -connect example.com:443 -servername example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates
```

```text
subject=CN = example.com
issuer=C = US, O = DigiCert Inc, CN = DigiCert Global G3 TLS ECC SHA384 2020 CA1
notBefore=...
notAfter=...
```

Check: does the subject match the name you asked for? Is today between `notBefore` and `notAfter`?

## 5. Hands-on practice

1. Run Part A. Request `/`, then a missing path, then run `curl -v` on one of them and read every line.
2. In another file, create `hello.txt` in the directory you serve and fetch it. Compare `curl URL` and `curl -I URL`.
3. Run `curl -I https://example.com`. List the headers you recognize. Which security headers are present or missing?
4. Run Part C. Write down the issuer and the expiry date.
5. Open Browser Developer Tools (F12), Network tab, load `https://example.com`, and find the same request and response you saw in `curl`.

## 6. Verification

- [ ] I can read a request and a response line by line.
- [ ] I can explain what 200, 301, 403, 404, and 500 mean.
- [ ] I saw the server log line for a request I made.
- [ ] I can find the issuer and expiry date of a certificate.
- [ ] My notes are saved in `03-networking/labs/04-http-tls.md`.

## 7. Check yourself

1. What is the difference between a `401` and a `403`?
2. Why does HTTP need cookies?
3. What does the `Secure` cookie flag do?
4. What three things does a TLS certificate let a browser verify?
5. Does HTTPS prevent SQL injection? Why or why not?

## 8. Ethics and safety note

`curl` to your own server or to `example.com` is fine. Sending requests to a real company's site is allowed only within the limits of its policy: no scanning, no high-rate requests, no probing for hidden paths unless the program permits it. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

```bash
nano 03-networking/labs/04-http-tls.md
git add -A && git commit -m "networking: complete lesson 04 http and tls"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `Address already in use` on port 8765 | An old server is still running | Stop it (`Ctrl+C`) or pick another port |
| `curl: (60) SSL certificate problem` | Untrusted or expired certificate | Read the message; do **not** just add `-k` without understanding why |
| `openssl` prints nothing | No network | Check lesson 01; try again |

## Further reading

- `man curl`
- MDN Web Docs: HTTP overview and HTTP status codes
- RFC 9110 (HTTP semantics)

## Answers

1. `401` means you have not proven who you are; `403` means the server knows who you are (or does not care) and refuses.
2. HTTP is stateless; a cookie carries a session identifier so the server can recognize the same user across requests.
3. The browser sends the cookie only over HTTPS.
4. That the server holds a certificate for the domain name you asked for, that a trusted CA signed it, and that it is within its validity dates.
5. No. TLS encrypts traffic in transit; SQL injection is a flaw in how the application builds database queries, and it travels happily over an encrypted connection.
