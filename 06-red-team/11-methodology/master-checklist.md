# Master Methodology Checklist

> Open this every time you start a new box. Work top to bottom.
> Never skip a phase. Never panic — just follow the list.

---

## Phase 0 — Prep

- [ ] Confirm target IP: `______`
- [ ] Confirm my IP: `______`
- [ ] Create working dir: `mkdir -p ~/cybersecurity/elite-platform/06-red-team/12-labs/<boxname>`
- [ ] Start note file: `notes.md`
- [ ] Confirm target is reachable: `ping -c 2 <target>`

---

## Phase 1 — Recon (Port Scanning)

- [ ] Fast scan all ports:
  `nmap -p- --min-rate 5000 -T4 -oN nmap-all.txt <target>`
- [ ] Service/version scan on open ports:
  `nmap -sC -sV -p <open_ports> -oN nmap-detail.txt <target>`
- [ ] UDP top ports (optional):
  `sudo nmap -sU --top-ports 50 <target>`
- [ ] Note every open port + service + version in `notes.md`

---

## Phase 2 — Enumeration (Per Service)

For each open port, work through the relevant section:

### HTTP/HTTPS (80, 443, 8080, 8000, ...)
- [ ] Browse to it — check title, headers, comments
- [ ] `whatweb http://<target>`
- [ ] `gobuster dir -u http://<target> -w /data/wordlists/SecLists/Discovery/Web-Content/common.txt`
- [ ] Check `/robots.txt`, `/sitemap.xml`, `/.git/`, `/backup/`
- [ ] View source — look for hints, emails, versions
- [ ] Check for CMS: `whatweb`, `wpscan`, `joomscan`

### SMB (139, 445)
- [ ] `smbclient -L //<target>/ -N`
- [ ] `enum4linux -a <target>`
- [ ] `smbmap -H <target>`
- [ ] Check for null sessions, share listing

### FTP (21)
- [ ] Anonymous login: `ftp <target>` (user: anonymous)
- [ ] `ls -la`, check for writable dirs

### SSH (22)
- [ ] Note version (may hint at CVEs)
- [ ] Try default creds if other services leak users

### Other services
- [ ] MySQL (3306), Redis (6379), MongoDB (27017) — check for no-auth
- [ ] SMTP (25) — user enumeration
- [ ] SNMP (161) — `snmpwalk -c public -v1 <target>`

---

## Phase 3 — Exploitation (Initial Foothold)

- [ ] Search for known CVEs for each version: `searchsploit <service> <version>`
- [ ] Try default/weak credentials
- [ ] Try web vulns (SQLi, LFI, upload, cmdi)
- [ ] Use Metasploit **only if allowed** (OSCP: 1 target only)
- [ ] Get a shell — note which user you land as: `______`
- [ ] **Stabilize the shell:**
  - Linux: `python3 -c 'import pty; pty.spawn("/bin/bash")'`
  - Then: `Ctrl+Z`, `stty raw -echo; fg`, `export TERM=xterm`

---

## Phase 4 — Post-Exploitation / PrivEsc

### Linux
- [ ] `id; hostname; uname -a; sudo -l`
- [ ] Run `linpeas.sh` (transfer via wget/curl/python http.server)
- [ ] Check SUID: `find / -perm -4000 2>/dev/null`
- [ ] Check cron: `cat /etc/crontab; ls -la /etc/cron.*`
- [ ] Check capabilities: `getcap -r / 2>/dev/null`
- [ ] Check writable files: `find / -writable -type f 2>/dev/null`
- [ ] Check kernel version for local exploits

### Windows
- [ ] `whoami /all; systeminfo; ipconfig /all`
- [ ] Run `winPEAS.exe`
- [ ] Check `whoami /priv` for SeImpersonate
- [ ] Check unquoted service paths: `wmic service get name,displayname,pathname,startmode | findstr /i "auto" | findstr /i /v "C:\Windows"`
- [ ] Check stored creds: `cmdkey /list`
- [ ] Check AlwaysInstallElevated

---

## Phase 5 — Loot & Document

- [ ] Root/SYSTEM proof: `cat /root/proof.txt` or `type C:\Users\Administrator\Desktop\proof.txt`
- [ ] Save every hash, credential, key found
- [ ] Screenshot or copy proof output
- [ ] Write up in `12-labs/<boxname>/writeup.md`:
  - Summary
  - Recon findings
  - Exploitation steps (commands used)
  - PrivEsc steps
  - Loot
  - Lessons learned

---

## Phase 6 — Cleanup & Review

- [ ] Kill any listeners: `jobs`, `kill %1`
- [ ] Remove uploaded tools (if required by RoE)
- [ ] Update progress tracker
- [ ] Note any new techniques learned in `11-methodology/techniques-learned.md`

---

## Emergency: If Stuck > 2 Hours

1. Re-read enumeration output — you missed something.
2. Check low-hanging fruit: default creds, anonymous access, public exploits.
3. Google: `<service> <version> exploit`
4. Check HackTricks: `https://book.hacktricks.xyz`
5. Ask for a **hint** (not a walkthrough) — use hint ladder.
6. Move on. Come back later with fresh eyes.
