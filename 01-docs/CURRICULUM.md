# Curriculum

The full learning path, in order. `./11-scripts/status.sh` reads the status marks below to build `00-progress/STATUS.md`.

Legend: ✅ complete, 🟡 in progress (being written, or written as a draft and not yet verified), ⬜ not started. Change the mark when a track or module changes.

Each module ends with a hands-on lab and a self-check. Lessons follow `01-docs/STYLE-GUIDE.md` and `12-templates/lesson.md`.

## How to use this curriculum

- **Beginners:** go top to bottom. Tracks A and B are prerequisites for everything else.
- **Pace:** 5 to 8 hours a week is realistic. Do not skip labs.
- **Prove it:** keep notes and command output in each module's `labs/` folder. That is your portfolio.

## Track 0: Foundations (everyone)

| # | Module | You will be able to | Location | Status |
|---|--------|--------------------|----------|--------|
| 0.1 | Ethics, law, lab safety | Decide what you may test and write a `SCOPE.md` | `01-docs/ETHICS-AND-LEGAL.md`, `04-bug-bounty/study/00-Project-Foundation/` | 🟡 |
| 0.2 | Lab setup and workflow | Rebuild this workstation from scratch | `01-docs/06-setup-from-scratch.md`, `11-scripts/` | 🟡 |

## Track A: Linux and RHCSA (certification: RHCSA)

| # | Module | You will be able to | Status |
|---|--------|--------------------|--------|
| A.01 | Linux foundations | Identify a system, move around, read system info | ✅ |
| A.02 | Shell and command line | Use pipes, redirection, grep, find | ✅ |
| A.03 | Files and filesystems | Explain the FHS, work with files and links | 🟡 |
| A.04 | Users, groups, permissions | Manage accounts and permissions, ACLs | 🟡 |
| A.05 | Processes and services | Control services with systemd | 🟡 |
| A.06 | Software management | Install and manage packages and repos | 🟡 |
| A.07 | Networking | Configure and troubleshoot networking | 🟡 |
| A.08 | SSH and remote administration | Use keys, harden SSH | 🟡 |
| A.09 | Storage and filesystems | Partition, format, mount | 🟡 |
| A.10 | LVM and swap | Create and extend logical volumes | 🟡 |
| A.11 | Firewall and security | Configure firewalld | 🟡 |
| A.12 | SELinux | Read denials, set contexts and booleans | 🟡 |
| A.13 | Logs and troubleshooting | Find the cause of a failure from logs | 🟡 |
| A.14 | Scheduled tasks | Use cron and systemd timers | 🟡 |
| A.15 | Containers | Run rootless containers with podman | 🟡 |
| A.16 | Bash automation | Write safe, reusable scripts | 🟡 |
| A.17 | RHCSA practical | Pass timed mock exams | 🟡 |
| A.18 | Security application | Apply Linux security to attack and defense | 🟡 |

Location: `02-linux/rhcsa-study/`. `02-linux/linux-study/` is a lighter beginner path; see its README for how it relates.

## Track B: Networking

| # | Module | You will be able to | Status |
|---|--------|--------------------|--------|
| B.01 | How networks work (OSI, TCP/IP) | Trace a packet end to end | ✅ |
| B.02 | Addressing and subnetting | Subnet by hand | ✅ |
| B.03 | DNS | Query and reason about DNS records | ✅ |
| B.04 | HTTP and TLS | Read an HTTP exchange and a certificate | ✅ |
| B.05 | Packet analysis | Capture and filter with tcpdump and Wireshark | ✅ |
| B.06 | Scanning with nmap | Scan safely and interpret results | ✅ |
| B.07 | Firewalls and segmentation | Design a simple segmented lab network | ✅ |

Location: `03-networking/`. Notes already exist in `06-red-team/01-recon/`; move them here when finished.

## Track C: Web and bug bounty

| # | Module | You will be able to | Status |
|---|--------|--------------------|--------|
| C.00 | Project foundation and rules of engagement | Read a policy and write `SCOPE.md` | ✅ |
| C.01 | Web foundations | Explain how HTTP, cookies, sessions work | ✅ |
| C.02 | Burp Suite | Intercept, modify, replay requests | ✅ |
| C.03 | Core vulnerabilities | Find and explain XSS, SQLi, IDOR, CSRF, SSRF, auth flaws | ✅ |
| C.04 | APIs and modern apps | Test REST and GraphQL | ✅ |
| C.05 | Reconnaissance | Map an attack surface within scope | ✅ |
| C.06 | Vulnerability validation | Prove impact without harm | ✅ |
| C.07 | Report writing | Write a report triagers accept | ✅ |
| C.08 | Authorized live testing | Run a full engagement on a real program | ✅ |
| C.09 | Specializations | Mobile, cloud, web3 | ✅ |
| C.10 | Advanced integration | Automate recon and triage | ✅ |

Location: `04-bug-bounty/study/`. Practice on OWASP Juice Shop before any live program.

## Track D: Reverse engineering and exploit development

| # | Module | You will be able to | Status |
|---|--------|--------------------|--------|
| D.01 | Binary basics (ELF, assembly, calling conventions) | Read simple disassembly | ✅ |
| D.02 | Static and dynamic analysis | Use Ghidra, radare2, GDB | ✅ |
| D.03 | Memory corruption | Explain and exploit a stack buffer overflow in your own lab | ✅ |
| D.04 | Protections (NX, canary, ASLR, PIE) | Explain and bypass each in a lab | ✅ |
| D.05 | ROP and ret2libc | Build a ROP chain | ✅ |
| D.06 | Format strings and heap | Exploit simple cases | ✅ |
| D.07 | CTF practice | Solve beginner and intermediate challenges | ✅ |

Location: `05-reverse-engineering/`, writeups in `14-documentation/writeups/`. Only analyze software you wrote, CTF binaries, or samples you are allowed to study.

## Track E: Red team (certification: OSCP)

| # | Module | Status |
|---|--------|--------|
| E.00 | Roadmap and tracker | ✅ |
| E.01 | Recon and enumeration | ✅ |
| E.02 | Web attacks | ✅ |
| E.03 | Exploitation | ✅ |
| E.04 | Password attacks | ✅ |
| E.05 | Linux privilege escalation | ✅ |
| E.06 | Windows privilege escalation | ✅ |
| E.07 | Active Directory | ✅ |
| E.08 | Pivoting and tunneling | ✅ |
| E.09 | Evasion | ✅ |
| E.10 | Payloads | ✅ |
| E.11 | Methodology and checklists | ✅ |
| E.12 | Labs (Metasploitable and others) | ✅ |
| E.13 | Tools | ✅ |
| E.14 | Report templates | ✅ |
| E.15 | Mock exams | ✅ |

Location: `06-red-team/`. Labs only, never on systems you do not own.

## Track F: Blue team

| # | Module | You will be able to | Status |
|---|--------|--------------------|--------|
| F.01 | Logging fundamentals | Know what to log and where it lives | ✅ |
| F.02 | Network detection (Suricata, Zeek) | Write and tune a detection rule | ✅ |
| F.03 | Host monitoring (Wazuh, auditd) | Detect suspicious host activity | ✅ |
| F.04 | Incident response | Run an incident using a standard process | ✅ |
| F.05 | Digital forensics | Acquire and analyze disk and memory | ✅ |
| F.06 | Detection engineering | Write Sigma rules mapped to MITRE ATT&CK | ✅ |

Location: `07-blue-team/`. Pair every attack you learn in Tracks C to E with its detection here.

## Track G: GRC

| # | Module | Status |
|---|--------|--------|
| G.01 | Risk assessment and risk register | ✅ |
| G.02 | NIST CSF and ISO 27001 overview | ✅ |
| G.03 | Policies and procedures | ✅ |
| G.04 | Audit evidence and reporting | ✅ |

Location: `08-grc/`.

## Track H: Infrastructure

| # | Module | Status |
|---|--------|--------|
| H.01 | Host-only lab network | ✅ |
| H.02 | Vulnerable targets (Juice Shop, DVWA, Metasploitable) | ✅ |
| H.03 | Snapshots and rebuilds | ✅ |
| H.04 | Containers for labs | ✅ |

Location: `09-infrastructure/`.

## Certification map

| Stage | Certification | Fed by |
|-------|---------------|--------|
| 1 | RHCSA | Track A |
| 2 | Bridge (suggested): eJPT or PNPT | Tracks B, C, E |
| 3 | OSCP | Tracks C, D, E |
| 4 | Blue team (suggested): Security+ then BTL1 or CySA+ | Tracks F, G |

The bridge and blue-team certifications are suggestions, not requirements.

## Suggested additions

These are not built yet. Add them when you are ready:

- A **capstone**: one full documented engagement against a practice target, ending in a report.
- A **cheat-sheet library** in `01-docs/cheatsheets/` (nmap, Burp, Linux permissions, SQL injection patterns).
- **Spaced-repetition flashcards** built from each lesson's self-check.
- A **public portfolio page** generated from `00-progress/STATUS.md` and your writeups.
