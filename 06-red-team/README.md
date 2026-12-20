# 06 — Red Team

**Goal:** OSCP (PEN-200) certification → CRTO follow-on
**Student:** Fredrick
**Start date:** 2026-10-15
**Pace:** Full-time, 6 days/week, 8-week sprint
**Host:** Parrot Security 7.4 "echo" (bare metal)
**Hypervisor:** KVM/QEMU + virt-manager
**VM storage:** `/data/libvirt-images` (pool: `data-pool`)

---

## Mission Statement

Become a competent, employable red team operator who can:
1. Enumerate any target methodically
2. Exploit web, Linux, and Windows systems
3. Attack Active Directory end-to-end
4. Pivot through segmented networks
5. Evade basic defenses
6. Write a professional penetration test report

---

## Ground Rules

- **All offensive activity stays in the lab.** Never scan, exploit, or attack anything outside the host-only network.
- **Lab subnet:** `192.168.56.0/24` (host-only, isolated from real network)
- **No tool runs against the internet** except for downloading VMs/wordlists.
- **Document everything** — every box, every command, every failure.
- **1 rest day per week** (non-negotiable — prevents burnout).

---

## Structure

| Folder | Purpose |
|---|---|
| `00-roadmap/` | 8-week plan, progress tracker, weekly goals |
| `01-recon/` | Nmap, enumeration, service discovery notes |
| `02-web-attacks/` | SQLi, LFI, upload, command injection |
| `03-exploitation/` | SearchSploit, PoC modification, MSF usage |
| `04-password-attacks/` | Hashcat, John, NTLM, network logins |
| `05-linux-privesc/` | SUID, cron, capabilities, kernel exploits |
| `06-windows-privesc/` | SeImpersonate, unquoted paths, tokens |
| `07-active-directory/` | Kerberoast, BloodHound, DCSync, PtH |
| `08-pivoting/` | chisel, ligolo-ng, proxychains, sshuttle |
| `09-evasion/` | AV/EDR bypass, obfuscation, LOLBins |
| `10-payloads/` | Custom shells, loaders, Python scripting |
| `11-methodology/` | Checklists, mind maps, exam strategy |
| `12-labs/` | Box writeups (HTB, PG, VulnHub) |
| `13-tools/` | Tool installs, configs, cheat sheets |
| `14-templates/` | Report templates, note templates |
| `15-mock-exams/` | Timed practice runs + reports |

---

## Certification Path

1. **OSCP (PEN-200)** — primary target, ~8 weeks
2. **CRTO** — follow-on, Cobalt Strike + AD + evasion

---

## Success Criteria (OSCP-Ready)

- [ ] Rooted 40+ boxes across Linux and Windows
- [ ] Completed 2 full Pro Labs (HTB Dante + one more)
- [ ] Can complete an AD chain in <4 hours
- [ ] Have a repeatable, documented methodology
- [ ] Passed 2 mock exams with 70+ points
- [ ] Written 2 full practice reports

---

## Curriculum status

All lesson tracks (`01`–`10`) plus methodology, tools, templates, and mock-exam
material are authored and committed. Each lesson follows the house template
(concept → commands → demonstration → hands-on → verification → check-yourself →
ethics → documentation → troubleshooting), is lab-only, and cross-links the
others into full OSCP attack chains. What remains is the hands-on work: root the
boxes and run the mock exams.

## Progress

See `00-roadmap/progress-tracker.md` for live tracking.

## Weekly Plans

See `00-roadmap/8-week-plan.md` for the day-by-day schedule.
