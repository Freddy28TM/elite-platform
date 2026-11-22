# Lesson 4 — Scanning with Nmap

## Why This Lesson Matters

Everything in red teaming starts with **scanning**. Before you can attack a target, you need to know:
- Is it alive?
- What ports are open?
- What services and versions are running?
- What OS is it?

**Nmap** is the tool that answers all of this. It's the first tool every red teamer learns, and the one you'll use on every single engagement.

---

## What Nmap Does

Nmap (Network Mapper) sends crafted packets to a target and analyzes the responses. From those responses, it can determine:

1. **Host discovery** — is the target alive?
2. **Port scanning** — which ports are open, closed, or filtered?
3. **Service detection** — what service is running on each open port?
4. **Version detection** — what version of that service?
5. **OS detection** — what operating system is the target running?
6. **Script scanning (NSE)** — run scripts to probe services further

---

## Nmap Scan Types

### Basic Scans

| Command | What it does |
|---|---|
| `nmap <target>` | Default scan — top 1000 TCP ports |
| `nmap -p 80,443 <target>` | Scan specific ports |
| `nmap -p- <target>` | Scan ALL 65535 TCP ports |
| `nmap -sn <target>` | Ping sweep only (no port scan) — host discovery |

### Scan Techniques

| Flag | Technique | Notes |
|---|---|---|
| `-sS` | SYN scan (stealth) | Default when run as root — fast, less detectable |
| `-sT` | TCP connect scan | Full handshake — used when not root |
| `-sU` | UDP scan | Slow but finds UDP services |
| `-sV` | Version detection | Tries to identify service versions |
| `-sC` | Default scripts | Runs safe NSE scripts |
| `-O` | OS detection | Guesses the OS |
| `-A` | Aggressive | Combines `-sV -sC -O` + traceroute |

### Timing

| Flag | Speed | When to use |
|---|---|---|
| `-T0` | Paranoid | Evasion — very slow |
| `-T1` | Sneaky | Evasion |
| `-T2` | Polite | Slow but less noisy |
| `-T3` | Normal | Default |
| `-T4` | Aggressive | Standard for labs and CTFs |
| `-T5` | Insane | Fast but unreliable |

For OSCP and labs: use `-T4`.

### Output

| Flag | Format |
|---|---|
| `-oN file.txt` | Normal text output |
| `-oX file.xml` | XML output |
| `-oG file.gnmap` | Grepable output |
| `-oA file` | All three at once (recommended) |

---

## The Standard Scan Workflow

Here's how a red teamer scans a target, step by step:

### Step 1 — Host Discovery

nmap -sn 192.168.56.0/24

Tells you which hosts are alive on the network.
Step 2 — Fast Full-Port Scan
bash

nmap -p- --min-rate 5000 -T4 <target> -oA scans/allports

Scans all 65,535 TCP ports quickly. Takes ~1-2 minutes per host.
Step 3 — Detail Scan on Open Ports

Once you know which ports are open:
bash

nmap -sC -sV -p <open_ports> -T4 <target> -oA scans/detail

This runs default scripts + version detection on just the open ports. Gives you service versions and often useful info (banners, shares, users).
Step 4 — UDP (Optional)
bash

sudo nmap -sU --top-ports 50 -T4 <target> -oA scans/udp

Top 50 UDP ports. Slow, but catches DNS, SNMP, etc.
Step 5 — Read the Output

Look for:

    Service names and versions — outdated versions may have known CVEs

    Banners — some services leak info

    Script output — may reveal users, shares, misconfigs

    OS guess — helps choose attack vectors

Why Version Detection Matters

If Nmap says:
text

80/tcp  open  http  Apache httpd 2.4.49

You can immediately search:
bash

searchsploit apache 2.4.49

That version (2.4.49) has a famous CVE (path traversal / RCE). Version detection turns a port number into an attack vector.
Nmap Scripting Engine (NSE)

NSE scripts extend Nmap's capabilities. They're in /usr/share/nmap/scripts/.

Categories:

    default — safe scripts, run with -sC

    safe — non-intrusive

    intrusive — may trip alarms

    vuln — checks for known vulnerabilities

    auth — authentication-related

    brute — brute force

Useful example:
bash

nmap --script vuln <target>

Runs vulnerability detection scripts against the target.

Common NSE scripts you'll use:

    smb-enum-shares — list SMB shares

    http-enum — brute directories on web servers

    dns-zone-transfer — try DNS zone transfer

    ftp-anon — check for anonymous FTP

Reading Nmap Output — Example
text

PORT     STATE    SERVICE       VERSION
21/tcp   open     ftp           vsftpd 2.3.4
22/tcp   open     ssh           OpenSSH 4.7p1
80/tcp   open     http          Apache httpd 2.2.8
139/tcp  open     netbios-ssn
445/tcp  open     microsoft-ds  Windows XP
3306/tcp open     mysql         MySQL 5.0.51a

What you see at a glance:

    vsftpd 2.3.4 → famous backdoor CVE-2011-2523

    Apache 2.2.8 → old, likely vulnerable

    MySQL 5.0.51a → old version

    445/tcp Windows XP → very old Windows, likely unpatched

This scan alone tells you where to attack. That's why scanning is the first skill you build.
Important Safety Notes

    Only scan what you're authorized to scan. Never scan the internet or random IPs.

    Never scan outside your lab network. Your scan targets are 192.168.56.x only.

    Scanning is noisy. Real networks log and alert on it. That's fine in a lab, but in a real engagement, RoE defines what's allowed.

Summary

    Nmap is the standard scanning tool

    Scan types: host discovery, port scans, service/version detection, OS detection, NSE scripts

    Standard workflow: discovery → fast full-port → detail scan → UDP → read output

    Use -T4 in labs (fast), -oA for output

    Version detection turns a port into an attack vector

    NSE scripts extend Nmap's power

    Only scan what you're authorized to scan

Key Terms
Term	Meaning
Nmap	The standard network scanner
NSE	Nmap Scripting Engine
SYN scan	Half-open scan (-sS) — fast, default as root
Connect scan	Full TCP handshake (-sT)
Version detection	-sV — identifies service versions
OS detection	-O — guesses OS
Timing template	-T0 to -T5 — controls scan speed
Output	-oA saves all formats
Check Your Understanding

Answer in your own words (short, plain — no copying):

   1. What are two things Nmap can tell you about a target?

   2. What does -sV do, and why is it important?

   3. What is the difference between -sS and -sT?

   4. Why is version detection so important for red teaming?

   5. What is one safety rule for scanning?

## Model Answers (My Own Understanding)

### Q1. What are two things Nmap can tell you about a target?

- Which ports are open, closed, or filtered
- What OS the target is running
- Host discovery (which hosts are alive on a network)

### Q2. What does `-sV` do, and why is it important?

`-sV` is the version detection flag. It tries to identify the specific version of the service running on a port.

It's important because the version tells you which CVEs may apply — turning a port number into an attack vector.

### Q3. What is the difference between `-sS` and `-sT`?

- `-sS` (SYN scan): the default when running as root. Fast and less detectable — sends a SYN, gets SYN-ACK, then sends RST instead of completing the handshake.
- `-sT` (TCP connect scan): completes the full TCP handshake. Used when not root (no raw socket access). Slower and more detectable.

### Q4. Why is version detection so important for red teaming?

Because the version of a service tells you which known vulnerabilities (CVEs) apply to it. With version info, you can search `searchsploit`, exploit-db, or Google for exploits — and turn a scan result into an attack plan.

### Q5. What is one safety rule for scanning?

Only scan systems you are authorized to scan. Never scan the internet or random IPs — that's illegal and unethical.
