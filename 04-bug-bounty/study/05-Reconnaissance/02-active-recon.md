---
title: Active Recon and Content Discovery
status: draft
level: intermediate
time: 90 min
created: 2026-12-20
prerequisites: [04-bug-bounty/study/05-Reconnaissance/01-passive-recon]
tools: [httpx, ffuf, nmap, nuclei]
lab-safe: yes
---

# Lesson 02: Active Recon and Content Discovery

> After this lesson you can resolve and probe in-scope hosts, discover hidden content with a wordlist, and run safe template-based checks — all throttled and in scope.

## 1. Concept

**Active recon** sends traffic to the target: resolving hosts, checking which are live, finding open ports, and discovering files and directories that aren't linked. This is where rate and scope discipline matter, because you are now touching their servers.

**Content discovery** (directory/parameter brute forcing) finds unlinked endpoints — `/admin`, `/backup.zip`, `/.git/` — by requesting names from a wordlist and keeping the hits.

## 2. Why it matters

- **Defender's view:** attackers find the endpoints you forgot to remove. Knowing what's reachable is half of defending it.
- **Attacker's view:** this stage produces the targets you'll actually test — but noisy or fast tooling can degrade a service (a forbidden denial-of-service) and get you banned.

## 3. Essential techniques

| Step | Tool | Note |
|------|------|------|
| Probe live hosts | `httpx` | status, title, tech per host |
| Port scan | `nmap` | in-scope IPs only; `-T2`/`-T3`, not aggressive |
| Content discovery | `ffuf` | throttle with `-rate`; filter noise with `-fc`/`-fs` |
| Known-issue checks | `nuclei` | templates; respect `-rl` rate limit |

## 4. Demonstration

*Run against your own Juice Shop (`127.0.0.1:3000`) or a host you own — never a real program outside scope.* Probe live hosts from your in-scope list:

```bash
echo "127.0.0.1:3000" | httpx -silent -status-code -title -tech-detect
```

```text
http://127.0.0.1:3000 [200] [OWASP Juice Shop] [Express]
```

Content discovery, throttled:

```bash
ffuf -u http://127.0.0.1:3000/FUZZ -w /usr/share/wordlists/dirb/common.txt \
  -rate 20 -mc 200,301,302,401,403 -fs 0
```

`-rate 20` caps requests per second to be gentle; `-mc` keeps interesting status codes. Everything that returns is a candidate to look at, not to attack blindly.

Template checks, rate-limited:

```bash
echo "http://127.0.0.1:3000" | nuclei -rl 20 -severity low,medium,high,critical
```

Read nuclei hits as leads to verify by hand (Stage 6), not as confirmed bugs.

## 5. Hands-on practice

1. Probe your in-scope list with `httpx` and record status/title/tech.
2. Run `ffuf` against your Juice Shop with a small wordlist and a low rate; list the paths found.
3. Run `nuclei` at a capped rate; pick one finding to verify later.
4. Write your personal rate/scope checklist to run before any active tool.
5. **Detection pairing:** content discovery is a burst of 404s from one source — see `07-blue-team/01-logging-fundamentals.md` and the Suricata threshold rule in `07-blue-team/rules/suricata/lab.rules`.

## 6. Verification

- [ ] Every host I touched is in my filtered in-scope list.
- [ ] I throttled every tool (`-rate`/`-rl`/`-T`).
- [ ] I have a candidate list for Stage 6, not a pile of unverified "bugs".

## 7. Check yourself

1. Why cap the request rate even when the program allows active scanning?
2. Why treat nuclei/ffuf hits as leads rather than findings?
3. What status codes are worth keeping in content discovery, and why 403?
4. How does content discovery look in the defender's logs?

## 8. Ethics and safety note

Fast or parallel scanning can overload a server — that is a denial-of-service, forbidden on essentially every program and potentially criminal. Throttle, scan only in-scope assets, and stop if the service degrades. Never run active tools against a target before confirming active testing is permitted.

## 9. Documentation

Save probe output and the candidate list to the target's **local** recon folder (git-ignored). Commit:

```bash
git add -A && git commit -m "bugbounty: complete C.05 lesson 02 (active recon)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| ffuf floods with 200s | Soft-404s | Filter by size (`-fs`) or words (`-fw`) |
| nmap slow/blocked | Rate or firewall | Lower timing; scan fewer ports |
| httpx shows nothing | Host not live / wrong scheme | Try both http and https |

## Further reading

- The httpx, ffuf, nmap, nuclei docs; `04-bug-bounty/scripts/recon.sh`

## Answers

1. Speed can degrade the service (a DoS) regardless of permission to scan; gentle scanning is both safer and stealthier.
2. They are automated guesses; impact must be confirmed manually before reporting.
3. 200/301/302 (exists), 401/403 (exists but protected — often the most interesting); 403 shows something is there and guarded.
4. A short burst of many 404s to varied paths from one source address.
