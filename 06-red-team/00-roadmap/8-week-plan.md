# 8-Week OSCP Plan

**Pace:** Full-time, ~30 hrs/week, 6 days on / 1 day off
**Profile:** Strong Python, intermediate Linux, beginner networking, 0 boxes
**Start:** 2026-10-15
**Target exam:** ~2026-12-10

---

## Week 1 — Foundations, Networking, First Blood
**Goal:** Kill the panic. Understand networking. Root 5 boxes.

- Day 1: Networking fundamentals (OSI, TCP/IP, subnets, DNS)
- Day 2: Lab setup — host-only network + first Linux VM
- Day 3: Nmap deep dive (scan types, NSE)
- Day 4: Boxes 1-2 (guided)
- Day 5: Enumeration methodology (SMB, HTTP, FTP, SSH)
- Day 6: Boxes 3-5 (semi-guided)
- Day 7: REST

**Outcome:** 5 boxes rooted, networking understood.

---

## Week 2 — Web Attacks
**Goal:** Own web exploitation. 8 boxes.

- Day 8: HTTP deep dive + Burp Suite
- Day 9: Directory brute forcing (Gobuster, ffuf)
- Day 10: SQL injection (manual + sqlmap)
- Day 11: LFI / RFI / file upload
- Day 12: Command injection + reverse shells
- Day 13: 3 web-heavy boxes
- Day 14: REST

**Outcome:** 13 total boxes, web methodology solid.

---

## Week 3 — Linux Privilege Escalation
**Goal:** Root Linux boxes without hints.

- Day 15: Linux priv esc methodology + linpeas
- Day 16: SUID, SGID, capabilities
- Day 17: Cron, PATH, wildcards
- Day 18: Kernel exploits + sudo misconfig
- Day 19: 3 easy Linux boxes
- Day 20: 3 medium Linux boxes
- Day 21: REST

**Outcome:** 21 total boxes.

---

## Week 4 — Windows Privilege Escalation
**Goal:** Root Windows boxes without hints.

- Day 22: Windows CLI + PowerShell + winPEAS
- Day 23: SeImpersonate / PrintSpoofer / GodPotato
- Day 24: Unquoted service paths + weak permissions
- Day 25: Token impersonation + stored credentials
- Day 26: 3 easy Windows boxes
- Day 27: 3 medium Windows boxes
- Day 28: REST

**Outcome:** 29 total boxes.

---

## Week 5 — Active Directory Part 1
**Goal:** Build AD lab. Understand AD attacks.

- Day 29: AD fundamentals (domains, trusts, Kerberos, LDAP)
- Day 30: Build AD lab (DC + 2 workstations)
- Day 31: AD enumeration (BloodHound, PowerView)
- Day 32: Kerberoasting, AS-REP roasting
- Day 33: Pass-the-Hash, Pass-the-Ticket
- Day 34: AD chain #1
- Day 35: REST

**Outcome:** Working AD lab, first AD chain owned.

---

## Week 6 — Active Directory Part 2
**Goal:** Complete AD chains under 4 hours.

- Day 36: ACL abuse, delegation attacks
- Day 37: DCSync, Golden Ticket
- Day 38: Trust relationships, cross-domain
- Day 39: AD chain #2 (timed)
- Day 40: AD chain #3 (timed)
- Day 41: HTB Pro Lab — Dante (start)
- Day 42: REST

**Outcome:** 3 AD chains, Pro Lab started.

---

## Week 7 — Pivoting, Evasion, Pro Lab
**Goal:** Multi-network exploitation.

- Day 43: Pivoting — chisel, ligolo-ng
- Day 44: SSH tunneling, proxychains
- Day 45: AV evasion basics
- Day 46: Pro Lab — Dante (continue)
- Day 47: Pro Lab — Dante (finish)
- Day 48: Methodology review
- Day 49: REST

**Outcome:** Pro Lab complete.

---

## Week 8 — Mock Exams & Polish
**Goal:** Exam-ready.

- Day 50: Mock Exam #1 (full 24h format)
- Day 51: Mock Exam #1 report
- Day 52: Review weak areas
- Day 53: Mock Exam #2 (full 24h format)
- Day 54: Mock Exam #2 report
- Day 55: Final methodology polish
- Day 56: REST

**Outcome:** Book the real OSCP.

---

## Rules
- Stuck on a box >2 hours? Take a hint or move on.
- Week too easy? Add boxes. Too hard? Extend it.
- Never skip fundamentals.
- 1 rest day per week — non-negotiable.

## Resources
- PEN-200 PDF (with exam purchase)
- TJ_NULL's OSCP-like box list
- Hack The Box (Active, Dante Pro Lab)
- Proving Grounds Practice
