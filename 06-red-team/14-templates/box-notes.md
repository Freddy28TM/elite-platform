# Box Notes — <BOXNAME>

> Copy to `12-labs/<boxname>/notes.md`. Fill as you go — never from memory later.

**Target IP:** `________`   **My IP:** `________`   **Date:** `________`
**OS (guess → confirmed):** `________`   **Difficulty:** `________`
**Status:** [ ] foothold  [ ] local.txt  [ ] root/SYSTEM  [ ] proof.txt  [ ] writeup

---

## 1. Recon

### Port scan
```
# nmap -p- --min-rate 5000 -T4 -oN nmap-all.txt <ip>
# nmap -sCV -p<ports> -oN nmap-det.txt <ip>
(paste results)
```

| Port | Service | Version | Notes |
|------|---------|---------|-------|
|      |         |         |       |

### Per-service enumeration
- **80/443:** whatweb / dirs / CMS / interesting paths →
- **445/139:** shares / null session / users →
- **21/22/other:** →

---

## 2. Foothold

- **Vector:** (CVE / web vuln / creds / misconfig)
- **Exact steps / commands:**
```
(commands + output)
```
- **Landed as:** `________`   **Shell stabilized?** [ ] yes
- **Credentials found:** (store here; redact in public writeup)

---

## 3. Privilege escalation

- **Enumeration:** linpeas/winPEAS highlights, `sudo -l`, SUID, services →
- **Vector chosen:** 
- **Exact steps / commands:**
```
(commands + output)
```
- **Now:** root / SYSTEM / <user>

---

## 4. Loot & proof

- `local.txt`: `________`
- `proof.txt` / root flag: `________`
- Proof screenshot taken (flag + `id`/`whoami` + IP in frame)? [ ] yes
- Hashes / keys / creds collected:

---

## 5. Lessons learned

- What took longest / what I missed first:
- New technique → add to `11-methodology/techniques-learned.md`:
- Would-do-faster-next-time:
