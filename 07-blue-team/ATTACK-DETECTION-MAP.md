# Attack ↔ Detection Map

> The spine of the platform: every offensive technique taught in Tracks C–E
> paired with how a defender notices it. Learn an attack, then come here for its
> detection — and vice versa. This is what turns the repo into one research
> centre instead of two disconnected halves.

How to read it: **Attack** (where it's taught) → **What it leaves behind**
(the observable) → **Detection** (lesson/rule/data source here) → **ATT&CK**.

Rules named `sigma/...` and `suricata/...` live in [`rules/`](rules/). Lessons
`NN-...` are in this folder; `06-red-team`/`04-bug-bounty` references are the
attack side.

---

## Reconnaissance & web

| Attack | Observable | Detection | ATT&CK |
|--------|-----------|-----------|--------|
| Content discovery / dir brute force (`06-red-team 02.02`, `04-bb recon`) | burst of 404s from one source | `suricata/web-attacks.rules` sid 1000014; `02-network-detection` | T1595.003 |
| SQL injection (`06-red-team 02.03`, `04-bb 03/02`) | `union select`, quotes, errors in URI/body | `suricata/web-attacks.rules` sid 1000010; app/WAF logs | T1190 |
| Command injection (`06-red-team 02.05`, `04-bb 03/02`) | shell metachars + `id`/`whoami` in params | `suricata/web-attacks.rules` sid 1000011 | T1190 |
| LFI / path traversal (`06-red-team 02.04`, `04-bb`) | `../`, `php://filter` in URI | `suricata/web-attacks.rules` sid 1000012–1000013 | T1190 |
| XSS (`04-bb 03/03`) | payload in request; **executes in browser** (server sees little) | weak server-side signal — see `06-detection-engineering` §practice; prefer WAF + CSP-report | T1059.007 |
| SSRF (`04-bb 03/05`) | outbound from server to internal/metadata IPs | egress monitoring, `02-network-detection` (Zeek conn log) | T1190 |

> Web-exploit detection on the wire is **high-noise, best-effort**. The stronger
> signal is usually the *result* (a web shell, an outbound reverse shell, a new
> process) — detect the consequence, not only the payload.

## Foothold & shells

| Attack | Observable | Detection | ATT&CK |
|--------|-----------|-----------|--------|
| Reverse shell (`06-red-team 03.03`, `10.01`) | odd outbound to attacker IP/port; shell process with socket | `02-network-detection` (Zeek/Suricata egress); host: shell with network parent | T1059 |
| Web shell dropped (`06-red-team 02.04`) | new file in web root; web server spawns `sh`/`cmd` | host monitoring (`03-host-monitoring`); FIM on web root | T1505.003 |
| File transfer in (linpeas/winPEAS) (`03.04`) | `wget`/`curl`/`certutil` fetching from odd IP | `sigma/windows-certutil-download.yml`; proxy logs | T1105 |

## Linux privilege escalation

| Attack | Observable | Detection | ATT&CK |
|--------|-----------|-----------|--------|
| Sudo misconfig abuse (`06-red-team 05.04`) | sudoers edit; unusual `sudo` to shell | `sigma/linux-new-sudoers-file.yml` (auditd `privilege`) | T1548.003 |
| Cron job hijack (`05.03`) | write to `/etc/cron*` | `sigma/linux-new-cron-job.yml` (auditd `schedule`) | T1053.003 |
| SUID/caps GTFOBins (`05.02`) | known binary spawning a shell with elevated euid | auditd exec + host monitoring; baseline SUID set | T1548.001 |
| New account / persistence (`06.04`-analogue) | write to `/etc/passwd`/`shadow` | `sigma/linux-new-local-account.yml` (auditd `identity`) | T1136.001 |
| systemd / sshd persistence | unit added; sshd_config weakened | `sigma/linux-new-systemd-service.yml`, `sigma/linux-sshd-config-change.yml` | T1543.002 / T1098.004 |

## Windows privilege escalation

| Attack | Observable | Detection | ATT&CK |
|--------|-----------|-----------|--------|
| SeImpersonate / Potato → SYSTEM (`06-red-team 06.02`) | service acct (`w3wp`/`sqlservr`) spawns `cmd`/`ps`; Potato binary | `sigma/windows-suspicious-potato-child.yml` | T1134.001 |
| Service misconfig (`06.03`) | `sc config` binPath change; new service | Sysmon service-install (EID 7045); `03-host-monitoring` | T1543.003 |
| Stored cred / LSASS dump (`06.04`) | SAM/SYSTEM hive save; LSASS read | Sysmon EID 10 (LSASS access); 4656 on SAM | T1003 |

## Active Directory

| Attack | Observable | Detection | ATT&CK |
|--------|-----------|-----------|--------|
| Kerberoasting (`06-red-team 07.03`) | 4769 TGS request with RC4 (0x17) | `sigma/windows-kerberoasting-4769.yml` | T1558.003 |
| AS-REP roasting (`07.03`) | 4768 AS-REQ, pre-auth not required | Security 4768 + RC4; tune per account | T1558.004 |
| BloodHound collection (`07.02`) | heavy LDAP/SMB enumeration from one host | 5145/LDAP volume; `02-network-detection` | T1087 |
| Pass-the-Hash / lateral (`07.04`) | 4624 type 3 NTLM from workstation→workstation | logon-type analytics; `03-host-monitoring` | T1550.002 |
| DCSync (`07.06`) | 4662 replication (`DS-Replication-Get-Changes`) from non-DC | Security 4662 GUID allow-list | T1003.006 |

## Defense evasion (and why detection shifts)

| Attack | Observable | Detection | ATT&CK |
|--------|-----------|-----------|--------|
| LOLBins (`06-red-team 09.02`) | trusted signed binary doing untrusted things | behavioural Sigma (e.g. `windows-certutil-download.yml`) | T1218 |
| Obfuscation / recompile (`09.01-02`) | **bytes change; behaviour doesn't** | detect behaviour/consequence, not hashes/signatures | T1027 |

> The evasion lessons exist so defenders understand *why* signature-only
> detection fails and behavioural detection (the Sigma rules here) is necessary.

---

## How to use this in study

1. **After each offensive lesson**, open this map, find the row, and read the
   paired detection lesson/rule. Ask: *would my own detection have caught me?*
2. **In the detection-engineering lab** (`06-detection-engineering`), give each
   rule a positive test (do the attack in the lab) and a negative test (a benign
   lookalike), and record both in `templates/detection.md`.
3. **Grow the map** as you add attacks and rules. Blank cells (e.g. a Sigma rule
   for AS-REP roasting or DCSync) are your next detection-engineering exercises.

Everything is lab-only. Run attacks only in your isolated lab, and collect logs
from machines you own. See [`../01-docs/ETHICS-AND-LEGAL.md`](../01-docs/ETHICS-AND-LEGAL.md).
