---
title: Server-Side Request Forgery (SSRF)
status: draft
level: advanced
time: 100 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/03-Core-Vulnerabilities/04-csrf]
tools: [burpsuite, curl, python3]
lab-safe: yes
---

# Lesson 05: Server-Side Request Forgery (SSRF)

> After this lesson you can find where a server fetches a URL you control, prove it reaches somewhere it should not in your own lab, and name the allowlist fix.

## 1. Concept

**SSRF** is when an application takes a URL from you and **the server** makes the request. Because the request comes from inside the network, it can reach things you cannot: internal services, admin panels on localhost, and cloud metadata endpoints.

Analogy: you ask the building's receptionist to "go fetch whatever is at this address". They have keys to rooms you don't, and they'll walk right in.

Common sinks: "import from URL", webhooks, PDF/image generators that fetch remote resources, link previews, and any `url=` parameter the server retrieves.

The fix is an **allowlist** of permitted destinations plus blocking internal ranges and redirects; blocklists of "bad" hosts are routinely bypassed.

## 2. Why it matters

- **Defender's view:** SSRF has caused major cloud breaches by reaching the metadata service (for example `169.254.169.254`) to steal credentials. Validate the destination against an allowlist and fetch only from where you must.
- **Attacker's view:** turns a simple "fetch this URL" feature into a window onto the internal network. High impact, so prove it minimally.

## 3. Essential techniques

| Step | What you do |
|------|-------------|
| Find a URL input | Anything the server fetches: `url`, `image`, `callback`, webhook, importer |
| Point it inward | `http://127.0.0.1:<port>`, `http://localhost`, internal hostnames |
| Prove reach | Use a port you control and watch for the server's connection |
| Test metadata (cloud labs only) | The provider's metadata IP — **only** in a lab you own |
| Try bypasses | Alternate IP encodings, redirects, `[::1]`, DNS rebinding |

## 4. Demonstration

*Illustrative; do this entirely on your own machine.* Run a listener the "server" will call, then point an SSRF-style fetch at it. Here one terminal is the victim-fetcher and one is your internal service:

```bash
# Terminal A: a private "internal" service the outside world shouldn't reach
python3 -m http.server 9000 --bind 127.0.0.1 &
echo "INTERNAL-SECRET" > index.html   # served from the current dir

# Terminal B: simulate the vulnerable server fetching a user-supplied URL
curl -s "http://127.0.0.1:9000/"
```

```text
INTERNAL-SECRET
```

In a real SSRF the second `curl` is the *application* acting on a URL you submitted in a form. To prove SSRF against a black-box target without an internal service to read, use an **out-of-band** listener (for example a Burp Collaborator or your own VPS) and submit its URL: a callback proves the server made the request. Finding sentence: *the server trusted a user-supplied URL and fetched it, and should have restricted destinations to an allowlist.*

## 5. Hands-on practice

1. Start the local "internal" service above. From a second process, fetch it to confirm the pattern (this stands in for the vulnerable fetcher).
2. In Juice Shop or a dedicated SSRF lab (PortSwigger Academy), find a feature that fetches a URL and point it at `127.0.0.1`.
3. Try two IP-encoding bypasses (e.g. `http://127.0.0.1`, `http://0177.0.0.1`, `http://[::1]`) and note which a naive blocklist would miss.
4. Write the allowlist rule that would stop your finding.
5. **Detection pairing:** read `07-blue-team/02-network-detection.md`. SSRF shows up as *outbound* connections from a server that normally doesn't initiate them. Sketch a rule that alerts on the app server connecting to internal/link-local ranges.

## 6. Verification

- [ ] I made a server-side fetch reach a destination the client shouldn't reach directly.
- [ ] I demonstrated one blocklist bypass.
- [ ] I can state the allowlist fix.
- [ ] I did not touch any real cloud metadata endpoint outside a lab I own.

## 7. Check yourself

1. Why can SSRF reach things the attacker's own browser cannot?
2. Why are blocklists of internal IPs unreliable? Give one bypass.
3. Why is an out-of-band callback the cleanest proof against a black-box target?
4. Why is cloud metadata (`169.254.169.254`) such a high-value SSRF target?

## 8. Ethics and safety note

SSRF can pivot into an organisation's internal network and cloud credentials. Point SSRF payloads at internal or metadata addresses **only** in infrastructure you own. On a real program, prove reach with a benign out-of-band callback or a localhost fetch and **stop** — do not enumerate the internal network, read metadata, or pivot. Doing so exceeds scope and can be a serious crime.

## 9. Documentation

Save the sink, the payload, the callback evidence, and your allowlist fix to `Labs/03-ssrf/`. Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.03 lesson 05 (ssrf)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Fetch is blocked | Scheme or host filtered | Try `http` vs `https`, an IP encoding, or a redirect |
| No visible response | Blind SSRF | Use an out-of-band listener to see the callback |
| Callback never arrives | Egress firewalled, or not vulnerable | Try localhost sinks; document the negative result |

## Further reading

- PortSwigger Academy: SSRF
- OWASP SSRF Prevention Cheat Sheet; cloud providers' metadata-hardening docs (IMDSv2, etc.)

## Answers

1. The request originates from the server, inside the trust boundary, so it reaches internal-only services.
2. Many encodings and redirects resolve to the same internal address (`0177.0.0.1`, `[::1]`, a DNS name that resolves internally); an allowlist of permitted destinations is robust where a blocklist is not.
3. It proves the server made an outbound request you controlled, even when no response is reflected back to you.
4. It can return temporary cloud credentials, giving access far beyond the one server.
