# Lesson 7 — Enumeration Methodology

## Why This Lesson Matters

Scanning tells you **what ports are open**.
Enumeration tells you **what those services actually do, who they trust, and how to attack them**.

A service version (like "vsftpd 2.3.4") is a starting point, not the whole picture. Enumeration digs deeper: users, shares, misconfigurations, default credentials, accessible files, version quirks.

**Rule:** Always enumerate before you exploit. The exploit is the last step, not the first.

---

## The Universal Enumeration Framework

For ANY service, follow these five steps:

### Step 1 — Identify

- **What is the service?** (name, purpose)
- **What version is it running?** (from Nmap `-sV`)
- **What protocol does it speak?** (TCP/UDP, plaintext/encrypted)

### Step 2 — Research

- **Is this version known to be vulnerable?**
  - `searchsploit <service> <version>`
  - Google: `<service> <version> exploit`
  - Check CVE databases (cve.mitre.org)

### Step 3 — Connect

- **Can I talk to the service without credentials?**
  - Anonymous login (FTP, SMB)
  - Null session (SMB)
  - Default credentials (admin/admin, root/root, etc.)
  - No-auth endpoints (MySQL, Redis)

### Step 4 — Enumerate

- **What can I learn from the service?**
  - Users / usernames
  - Shares / directories / files
  - Version banners / headers / comments
  - Config files / leaked info
  - Writable areas

### Step 5 — Plan

- **What's my way in?**
  - Known CVE → searchsploit → exploit
  - Weak credentials → brute force or guess
  - Misconfiguration → abuse it
  - Anonymous access → explore, find loot

---

## Per-Service Enumeration Guide

Use this as a quick reference. Each section lists the specific commands and things to look for.

### FTP (21, 2121)
- Try **anonymous login**: `ftp <target>` (user: `anonymous`, pass: anything)
- `nmap --script ftp-anon <target>`
- Try default creds: `admin:admin`, `ftp:ftp`, `anonymous:anonymous`
- Look for **writable directories**
- Check version for known CVEs
- Files in the FTP root might contain credentials

### SSH (22)
- Version matters (some old versions have CVEs, but rare)
- Try **default credentials** if you found users elsewhere
- If you have a private key from another service, try it here
- SSH is usually a **credential** attack, not an exploit

### Telnet (23)
- **Plaintext** protocol — everything is visible in packets
- Try **default credentials**
- Often same creds as SSH

### SMTP (25)
- User enumeration: `VRFY <username>` command
- `nmap --script smtp-enum-users <target>`
- Check for **open relay** (misconfiguration)

### DNS (53)
- Try **zone transfer**: `dig axfr @<target> <domain>`
- This dumps ALL hostnames/IPs in the zone — huge intel win
- `nmap --script dns-zone-transfer <target>`

### HTTP/HTTPS (80, 443, 8080, 8180)
- **This is the biggest attack surface** on most boxes
- `whatweb http://<target>` — identify tech stack
- `curl -I http://<target>` — check headers
- Browse to the site — look at source, comments, links
- `gobuster dir -u http://<target> -w <wordlist>` — find hidden dirs/files
- Check `/robots.txt`, `/sitemap.xml`, `/.git/`, `/admin/`, `/backup/`
- Look for CMS (WordPress, Joomla, Drupal) — use `wpscan`, `joomscan`
- Default admin pages: `/admin`, `/manager`, `/phpmyadmin`

### SMB (139, 445)
- `smbclient -L //<target>/ -N` — list shares (null session)
- `enum4linux -a <target>` — full enumeration (users, shares, policies)
- `smbmap -H <target>` — list shares with permissions
- Look for **writable shares** — drop a payload
- Check version for CVEs (like Samba 3.0.20 usermap_script)

### NFS (2049)
- `showmount -e <target>` — list exported directories
- Mount with: `mount -t nfs <target>:/export /mnt`
- Look for **world-readable** or **writable** exports
- If `no_root_squash` is set, you can be root on the share

### MySQL (3306)
- `mysql -h <target> -u root` — try with no password
- Try default: `root:root`, `root:password`, `root:mysql`
- `nmap --script mysql-info,mysql-enum <target>`
- If in, dump databases and hashes

### PostgreSQL (5432)
- `psql -h <target> -U postgres` — try no password
- Try default creds: `postgres:postgres`

### VNC (5900)
- Try no-auth connection with `vncviewer`
- Try common passwords: `password`, `admin`, `vnc`

### IRC (6667)
- Connect with `nc <target> 6667`
- Some versions have backdoors
- Look for version in the banner

### Tomcat (8180)
- Try `/manager/html` — default creds `tomcat:tomcat`
- If you get manager access, **deploy a WAR** (webshell)
- Common on Java web apps

---

## The Enumeration Mindset

When you see a service, ask:

1. **What does it do normally?** (file transfer, remote login, web serving)
2. **What could go wrong?** (misconfig, weak creds, old version)
3. **Can I get anything without credentials?** (anon, null, default)
4. **What other services might share credentials with this one?** (users reused)
5. **What CVE applies to this version?** (searchsploit)

**Don't jump to the exploit.** Enumerate first. **80% of OSCP boxes are rooted because someone enumerated thoroughly, not because they exploited a CVE.**

---

## Enumeration Tools Quick Reference

| Tool | What it does |
|---|---|
| `nmap -sC -sV -Pn` | Service + version + default scripts |
| `whatweb` | Web tech fingerprinting |
| `gobuster` / `ffuf` | Directory brute forcing |
| `smbclient` / `smbmap` | SMB share enumeration |
| `enum4linux` | Full SMB/NetBIOS enumeration |
| `showmount` | NFS export list |
| `nikto` | Web server scanner |
| `searchsploit` | Local exploit DB search |
| `dig` / `host` / `nslookup` | DNS queries |
| `curl` | HTTP requests (manual) |
| `nc` / `netcat` | Connect to anything |

---

## The Golden Rule

**Enumeration is 80% of the work.**

Amateurs:
- Scan → find a port → try to exploit immediately → fail

Professionals:
- Scan → enumerate every service deeply → find 3 possible paths → pick the best → exploit → succeed

**Enumerate. Then exploit.**

---

## Check Your Understanding

Answer these in your own words (short, plain — no copying):

1. Why is enumeration more important than the exploit itself?
2. What does "anonymous login" mean, and which two services commonly allow it?
3. Name three tools you'd use on a web service (port 80) and what each does.
4. What is a null session, and why is it useful?
5. You scan a target and see port 445 (SMB) open with "Samba 3.0.20." What are your **first three actions**? (In order.)

## Model Answers (My Understanding)

### Q1. Why is enumeration more important than the exploit itself?

Enumeration tells me what services are running, what versions, who they trust, and how I might attack them. The exploit is just the final step — if I don't enumerate first, I'm guessing. 80% of the work is enumeration.

### Q2. What does "anonymous login" mean, and which two services commonly allow it?

Anonymous login means connecting to a service without real credentials. FTP commonly allows `anonymous` as a username with any password. SMB allows "null sessions" (no credentials at all).

### Q3. Name three tools you'd use on a web service (port 80) and what each does.

- **curl** — check HTTP headers, fetch raw content
- **gobuster** — brute-force directories and files
- **whatweb** — identify the technology stack (server, CMS, frameworks)

### Q4. What is a null session, and why is it useful?

A null session is an **SMB connection made with no username and no password**. When SMB allows null sessions, an attacker can enumerate users, shares, groups, and system policies **without any credentials**. It's an authentication bypass — a misconfiguration in the SMB service. Enumeration tools like `enum4linux` and `smbclient -N` use null sessions.

### Q5. You scan a target and see port 445 (SMB) open with "Samba 3.0.20." What are your first three actions?

1. **Enumerate shares** — `smbclient -L //<target>/ -N` and `smbmap -H <target>` — see what's accessible anonymously
2. **Search for exploits** — `searchsploit samba 3.0.20` — find the known CVE (CVE-2007-2447 usermap_script)
3. **Try anonymous/null session access** — can we read/write any shares without credentials?

If enumeration finds a working exploit path → exploit it. If not → look deeper at files, configs, or other services.
