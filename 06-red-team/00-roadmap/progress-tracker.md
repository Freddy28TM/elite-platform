# OSCP Progress Tracker

**Start:** 2026-10-15
**Target exam:** ~2026-12-10 (8 weeks)
**Pace:** Full-time, 6 days on / 1 day off

---

## Overall

| Phase | Status | Boxes |
|---|---|---|
| Week 1 — Foundations | 🟡 | 3 / 5 |
| Week 2 — Web | ⬜ | 0 / 8 |
| Week 3 — Linux PrivEsc | ⬜ | 0 / 8 |
| Week 4 — Windows PrivEsc | ⬜ | 0 / 8 |
| Week 5 — AD Part 1 | ⬜ | 0 / 3 |
| Week 6 — AD Part 2 | ⬜ | 0 / 3 |
| Week 7 — Pivot + Pro Lab | ⬜ | 0 / 1 |
| Week 8 — Mock Exams | ⬜ | 0 / 2 |

Legend: ⬜ not started · 🟡 in progress · ✅ done

> **Boxes** = machines *you* root hands-on (your work). Curriculum content below
> is separate: the lesson material itself.

---

## Curriculum Content (lesson material authored)

All teaching material across the track is written and committed (2026-12-20).
This is the reference you study from; rooting the boxes is still yours to do.

| Track | Lessons | Status |
|---|---|---|
| 01-recon | 7 lessons | ✅ |
| 02-web-attacks | HTTP/Burp, content discovery, SQLi, LFI/RFI/upload, cmd injection | ✅ |
| 03-exploitation | searchsploit/PoC, Metasploit, reverse/bind shells, stabilization+transfer | ✅ |
| 04-password-attacks | wordlists/rules, hash cracking, network login attacks | ✅ |
| 05-linux-privesc | methodology+linpeas, SUID/caps, cron/PATH/wildcards, sudo/kernel | ✅ |
| 06-windows-privesc | enumeration, token/Potato, services/perms, stored creds | ✅ |
| 07-active-directory | fundamentals, enumeration, Kerberoast/AS-REP, PtH/PtT, ACL/delegation, DCSync | ✅ |
| 08-pivoting | concepts, SSH/proxychains, chisel/ligolo | ✅ |
| 09-evasion | AV/EDR concepts, obfuscation/LOLBins | ✅ |
| 10-payloads | reverse-shell reference, msfvenom, Python loaders | ✅ |
| 11-methodology | master checklist, OSCP exam strategy, techniques log | ✅ |
| 13-tools | toolkit setup + cheat sheet | ✅ |
| 14-templates | box-notes, pentest-report | ✅ |
| 15-mock-exams | exam format/rules, report template | ✅ |

---

## Week 1 — Foundations, Networking, First Blood

- [ ] Day 1: Networking fundamentals notes
- [ ] Day 2: Lab network + Metasploitable 2 running
- [ ] Day 3: Nmap cheatsheet
- [ ] Day 4: Boxes 1-2 rooted + writeups
- [ ] Day 5: Enumeration methodology
- [ ] Day 6: Boxes 3-5 rooted + writeups
- [ ] Day 7: REST

**Boxes:**
- [x] Box 1: Metasploitable 2 — vsftpd 2.3.4 backdoor (root)
- [x] Box 2: Metasploitable 2 — Port 1524 bind shell (root)
- [x] Box 3: Metasploitable 2 — Samba usermap_script RCE (root)
- [ ] Box 4: ______
- [ ] Box 5: ______

---

## Week 2 — Web Attacks

- [ ] Day 8: HTTP notes + Burp configured
- [ ] Day 9: Directory brute force cheatsheet
- [ ] Day 10: SQLi notes + sqlmap
- [ ] Day 11: LFI/RFI/upload notes
- [ ] Day 12: Command injection + shells
- [ ] Day 13: 3 web boxes rooted
- [ ] Day 14: REST

**Boxes:**
- [ ] Box 6: ______
- [ ] Box 7: ______
- [ ] Box 8: ______
- [ ] Box 9: ______
- [ ] Box 10: ______
- [ ] Box 11: ______
- [ ] Box 12: ______
- [ ] Box 13: ______

---

## Week 3 — Linux PrivEsc

- [ ] Day 15: Methodology + linpeas
- [ ] Day 16: SUID/SGID/capabilities
- [ ] Day 17: Cron/PATH/wildcards
- [ ] Day 18: Kernel exploits + sudo
- [ ] Day 19: 3 easy Linux boxes
- [ ] Day 20: 3 medium Linux boxes
- [ ] Day 21: REST

**Boxes:**
- [ ] Box 14: ______
- [ ] Box 15: ______
- [ ] Box 16: ______
- [ ] Box 17: ______
- [ ] Box 18: ______
- [ ] Box 19: ______
- [ ] Box 20: ______
- [ ] Box 21: ______

---

## Week 4 — Windows PrivEsc

- [ ] Day 22: Windows CLI + winPEAS
- [ ] Day 23: SeImpersonate / PrintSpoofer / GodPotato
- [ ] Day 24: Unquoted paths + weak perms
- [ ] Day 25: Token impersonation + stored creds
- [ ] Day 26: 3 easy Windows boxes
- [ ] Day 27: 3 medium Windows boxes
- [ ] Day 28: REST

**Boxes:**
- [ ] Box 22: ______
- [ ] Box 23: ______
- [ ] Box 24: ______
- [ ] Box 25: ______
- [ ] Box 26: ______
- [ ] Box 27: ______
- [ ] Box 28: ______
- [ ] Box 29: ______

---

## Week 5 — AD Part 1

- [ ] Day 29: AD fundamentals
- [ ] Day 30: AD lab built (DC + 2 workstations)
- [ ] Day 31: BloodHound + PowerView
- [ ] Day 32: Kerberoasting + AS-REP
- [ ] Day 33: PtH + PtT
- [ ] Day 34: AD chain #1
- [ ] Day 35: REST

---

## Week 6 — AD Part 2

- [ ] Day 36: ACL abuse + delegation
- [ ] Day 37: DCSync + Golden Ticket
- [ ] Day 38: Trust relationships
- [ ] Day 39: AD chain #2 (timed)
- [ ] Day 40: AD chain #3 (timed)
- [ ] Day 41: Pro Lab Dante (start)
- [ ] Day 42: REST

---

## Week 7 — Pivot, Evasion, Pro Lab

- [ ] Day 43: chisel + ligolo-ng
- [ ] Day 44: SSH tunnels + proxychains
- [ ] Day 45: AV evasion basics
- [ ] Day 46: Pro Lab Dante (continue)
- [ ] Day 47: Pro Lab Dante (complete)
- [ ] Day 48: Methodology review
- [ ] Day 49: REST

---

## Week 8 — Mock Exams

- [ ] Day 50: Mock Exam #1
- [ ] Day 51: Mock #1 report
- [ ] Day 52: Weak area review
- [ ] Day 53: Mock Exam #2
- [ ] Day 54: Mock #2 report
- [ ] Day 55: Final polish
- [ ] Day 56: REST

---

## OSCP Readiness

- [ ] 40+ boxes rooted
- [ ] AD chain under 4 hours
- [ ] Pro Lab complete
- [ ] 2 mock exams passed (70+)
- [ ] 2 full reports written
- [ ] Repeatable methodology
- [ ] Exam booked

