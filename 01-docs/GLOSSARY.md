# Glossary

Plain-language definitions. Add a term the first time you use it in a lesson.

## Core ideas

| Term | Meaning |
|------|---------|
| **Authorization** | Permission from the system's owner to test it. Without it, testing is illegal. |
| **Scope** | The list of assets and actions a program or client allows you to test. |
| **Rules of engagement (RoE)** | The conditions of a test: allowed methods, times, rate limits, contacts. |
| **Safe harbor** | A promise by a program not to take legal action against good-faith research that follows its rules. |
| **VDP** | Vulnerability Disclosure Program: accepts reports, usually no payment. |
| **Bug bounty** | A program that pays for valid vulnerability reports. |
| **Triage** | The program's process of validating and prioritizing a report. |
| **Duplicate** | A report of something already reported. Normally not paid. |
| **Responsible disclosure** | Reporting privately and giving the owner time to fix before telling anyone else. |

## Recon and testing

| Term | Meaning |
|------|---------|
| **Attack surface** | Everything an attacker could interact with: hosts, endpoints, parameters, accounts. |
| **Passive recon** | Gathering information without touching the target (public records, certificate logs, archives). |
| **Active recon** | Interacting with the target (port scans, crawling). Needs permission. |
| **Enumeration** | Listing what exists: subdomains, directories, users, services. |
| **Fuzzing** | Sending many unusual inputs to see how software reacts. |
| **Proof of concept (PoC)** | The smallest demonstration that a vulnerability is real. |
| **Impact** | What an attacker could actually do with the bug. It decides severity. |

## Vulnerabilities

| Term | Meaning |
|------|---------|
| **CVE** | A public identifier for a known vulnerability (for example CVE-2021-44228). |
| **CVSS** | A 0 to 10 score for the severity of a vulnerability. |
| **XSS** | Cross-site scripting: attacker-controlled script runs in another user's browser. |
| **SQL injection (SQLi)** | Input changes a database query's meaning. |
| **IDOR** | Insecure direct object reference: changing an ID shows or changes someone else's data. |
| **CSRF** | Cross-site request forgery: tricking a logged-in user's browser into sending a request. |
| **SSRF** | Server-side request forgery: making a server send requests for you. |
| **Privilege escalation** | Gaining more rights than you were given. |
| **Business logic flaw** | The app works as coded but the rules can be abused (for example, price tampering). |

## Exploit development

| Term | Meaning |
|------|---------|
| **Buffer overflow** | Writing past the end of a memory buffer. |
| **Shellcode** | Small machine code a payload executes. |
| **NX / DEP** | Marks memory as non-executable so injected code will not run. |
| **Stack canary** | A secret value that detects stack overwrites. |
| **ASLR** | Randomizes memory addresses each run. |
| **PIE** | Position-independent executable: the program itself is randomized under ASLR. |
| **ROP** | Return-oriented programming: chaining existing code snippets to bypass NX. |
| **ret2libc** | Returning into library functions (such as `system`) instead of injecting code. |

## Red and blue team

| Term | Meaning |
|------|---------|
| **Lateral movement** | Moving from one compromised system to others. |
| **Pivoting** | Using a compromised host as a stepping stone into a network. |
| **C2** | Command and control: how an operator manages compromised hosts in an authorized exercise. |
| **SIEM** | A system that collects and correlates logs for detection. |
| **IOC** | Indicator of compromise: a trace such as a hash, IP, or domain. |
| **MITRE ATT&CK** | A catalog of attacker techniques used to describe and detect behavior. |
| **IR** | Incident response: preparation, detection, containment, eradication, recovery, lessons learned. |
| **Threat hunting** | Proactively searching for attackers who evaded alerts. |
| **Sigma** | A vendor-neutral format for writing detection rules. |
| **False positive** | An alert raised by harmless activity. |
| **Baseline** | A record of the known good state, used to spot changes. |
| **Chain of custody** | The record of who held evidence, and when. |
| **Triage** | Deciding quickly what is real and what comes first. |

## Governance

| Term | Meaning |
|------|---------|
| **GRC** | Governance, risk, and compliance. |
| **Risk register** | A table of risks with likelihood, impact, owner, and treatment. |
| **NIST CSF** | A framework of cybersecurity outcomes (Identify, Protect, Detect, Respond, Recover; v2.0 adds Govern). |
| **ISO 27001** | An international standard for an information security management system. |
| **CIS Controls** | A prioritised list of security actions. |
| **Residual risk** | The risk that remains after controls are applied. |
| **Statement of Applicability** | The ISO 27001 record of which controls apply, and why. |

## Linux administration

| Term | Meaning |
|------|---------|
| **ACL** | Access control list: permissions for extra named users or groups. |
| **setgid directory** | A directory whose new files inherit its group. |
| **SELinux context** | The label that decides what a process may do with a file or port. |
| **LVM** | Logical volume manager: a flexible layer between disks and filesystems. |
| **systemd unit** | Something systemd manages, such as a service, timer, or mount. |
| **autofs** | A service that mounts filesystems when they are opened. |
