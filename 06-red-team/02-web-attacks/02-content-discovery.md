---
title: Directory and Content Discovery
status: draft
level: beginner
time: 60 min
created: 2026-12-20
prerequisites: [02-web-attacks/01-http-and-burp]
tools: [ffuf, gobuster, feroxbuster, seclists]
lab-safe: yes
---

# Lesson 02.02 — Directory and Content Discovery

> After this lesson you can brute-force hidden directories, files, and virtual hosts on a lab web server and read the results sensibly.

## 1. Concept

Web servers host far more than what's linked on the homepage: `/admin`, `/backup.zip`, `/.git/`, old pages, API endpoints. **Content discovery** throws a wordlist of likely names at the server and watches which ones respond. This is the web equivalent of enumeration — do it before you exploit.

Analogy: the site's menu is what they *want* you to see; content discovery is checking every unlabeled door in the building.

New terms (→ `GLOSSARY.md`): **fuzzing**, **wordlist**, **virtual host (vhost)**, **status/size filtering**.

## 2. Why it matters

- **Defender's view:** these scans are loud (hundreds of 404s) and show up clearly in access logs — a detection opportunity and a reminder to remove stale/backup files.
- **Attacker's view:** the real foothold is often an unlinked admin panel, an exposed `.git`, or a `backup.sql`. You find them only by looking.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `ffuf -w WL -u http://target/FUZZ` | Fuzz the `FUZZ` keyword position |
| `ffuf -w WL -u http://target/FUZZ -e .php,.txt,.bak` | Try extensions too |
| `ffuf ... -mc 200,301,403` | Match only these status codes |
| `ffuf ... -fs 1234` | Filter out a boilerplate response size |
| `gobuster dir -u http://target -w WL -x php,txt` | Classic directory brute force |
| `feroxbuster -u http://target -w WL` | Recursive discovery |
| `ffuf -w hosts.txt -u http://target -H 'Host: FUZZ.target'` | Virtual-host discovery |

Common wordlists (SecLists): `Discovery/Web-Content/common.txt`, `.../directory-list-2.3-medium.txt`, `.../raft-*`.

## 4. Demonstration

```bash
ffuf -w /usr/share/seclists/Discovery/Web-Content/common.txt \
     -u http://192.168.56.141/FUZZ -e .php,.txt,.bak -mc 200,301,403
```

```text
admin               [Status: 301, Size: 310]
backup.bak          [Status: 200, Size: 1829]
index.php           [Status: 200, Size: 5120]
robots.txt          [Status: 200, Size: 54]
```

What to notice:

- `admin` (301) → a directory worth browsing.
- `backup.bak` (200) → download it immediately; backups leak source and creds.
- If every result shows the *same* size, the server returns a generic page for everything → filter it with `-fs <size>` and re-run.

Always check the obvious by hand too:

```bash
curl -s http://192.168.56.141/robots.txt
curl -s http://192.168.56.141/.git/HEAD
```

## 5. Hands-on practice

Target: *a lab web app only.*

1. Run `ffuf` with `common.txt` against the site root.
2. Add `-e .php,.txt,.bak,.zip` and re-run; note new hits.
3. If results are noisy, identify the boilerplate size and filter with `-fs`.
4. Manually fetch `/robots.txt`, `/sitemap.xml`, `/.git/HEAD`.
5. Pick one interesting path and explore it in the browser/Burp.

## 6. Verification

- [ ] I found at least one path not linked from the homepage.
- [ ] I filtered noise by status code and/or size.
- [ ] I checked `robots.txt` and `.git` by hand.
- [ ] I followed one finding into a real page.

## 7. Check yourself

1. Why brute-force content instead of just crawling links?
2. What does `-fs` do and when do you need it?
3. Name three high-value files/paths worth checking first.
4. What is vhost discovery and when do you need it?

(Answers at the bottom.)

## 8. Ethics and safety note

Content discovery sends thousands of requests and can disrupt a fragile server. Only run it against lab targets or with explicit authorization, and throttle (`-rate`) if asked. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save the ffuf command, wordlist used, and interesting hits to `12-labs/<box>/`. Commit:

```bash
git add -A && git commit -m "redteam: add web 02.02 (content discovery)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Every path "found" (same size) | Server returns generic 200 | Filter with `-fs <size>` or `-fw <words>` |
| All 403 | WAF / path style | Try trailing slash, different wordlist, vhost by name |
| Too slow | Big list / rate limit | Smaller list first (`common.txt`); tune `-t` threads |
| No `.php` hits | Not a PHP app | Match the stack: try `.aspx`, `.jsp`, none |

## Further reading

- SecLists repo README; ffuf and feroxbuster docs.

## Answers

1. Because the most valuable resources (admin panels, backups, old files) are usually unlinked and invisible to a crawler.
2. It filters out responses of a given byte size — used to hide a generic "not found"/redirect page so real hits stand out.
3. `/.git/`, `/backup*` or `*.bak/*.zip/*.sql`, and `/admin` (also `robots.txt`).
4. Requesting the same IP with different `Host:` headers to find sites served only by hostname; needed when one IP hosts multiple apps.
