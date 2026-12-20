# Techniques Learned

> A running log of techniques you've actually used and understood — your personal
> quick-reference. Add a row the moment something works on a box, in your own
> words. This is the single most valuable file you'll build: by exam day it's
> your custom cheat sheet.

Format: one short entry per technique. Keep it terse. Link the box where you
first used it (`12-labs/<box>/`).

---

## Template for a new entry

```
### <Technique name>
- **Category:** recon | web | exploit | password | linux-privesc | windows-privesc | AD | pivot | evasion
- **When to use:** <the signal that makes you reach for it>
- **Command / steps:** <the exact thing that worked, LHOST etc. as placeholders>
- **Gotcha:** <what tripped you up / how you knew it worked>
- **First used on:** 12-labs/<box>/
```

---

## Examples (replace with your own as you go)

### vsftpd 2.3.4 backdoor
- **Category:** exploit
- **When to use:** nmap shows `vsftpd 2.3.4` on FTP
- **Command / steps:** `searchsploit vsftpd 2.3.4` → run the PoC against target IP → root bind shell on 6200
- **Gotcha:** read the PoC first; the backdoor triggers on a `:)` username
- **First used on:** 12-labs/metasploitable2/

### SUID GTFOBins breakout
- **Category:** linux-privesc
- **When to use:** `find / -perm -4000` shows a non-standard SUID binary
- **Command / steps:** look up the binary on GTFOBins "SUID" → run its one-liner with `/bin/sh -p`
- **Gotcha:** use `-p` or the shell drops the elevated euid
- **First used on:** 12-labs/<box>/

### SeImpersonate → SYSTEM (PrintSpoofer)
- **Category:** windows-privesc
- **When to use:** `whoami /priv` shows `SeImpersonatePrivilege Enabled`
- **Command / steps:** `.\PrintSpoofer64.exe -i -c cmd.exe`
- **Gotcha:** pick the Potato for the OS version (PrintSpoofer/GodPotato modern; JuicyPotato old)
- **First used on:** 12-labs/<box>/

### Kerberoast → crack → reuse
- **Category:** AD
- **When to use:** any valid domain cred + a service (SPN) account exists
- **Command / steps:** `impacket-GetUserSPNs corp/u:pass -dc-ip DC -request` → `hashcat -m 13100`
- **Gotcha:** fix clock skew (`ntpdate DC`) first or you get KRB_AP_ERR_SKEW
- **First used on:** 12-labs/<ad-lab>/

### ligolo-ng pivot
- **Category:** pivot
- **When to use:** dual-homed foothold, need the whole hidden subnet
- **Command / steps:** proxy on attacker + agent on pivot → `session`/`start` → `ip route add <subnet> dev ligolo`
- **Gotcha:** bring the `ligolo` tun interface up first; use 443 for the callback
- **First used on:** 12-labs/<box>/

---

_Add yours below. By the exam this should be dozens of entries deep._
