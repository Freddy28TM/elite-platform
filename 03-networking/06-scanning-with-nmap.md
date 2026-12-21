---
title: Scanning with nmap
status: draft
level: beginner
time: 75 min
created: 2026-12-21
prerequisites: [03-networking/05-packet-analysis]
tools: [nmap]
lab-safe: yes
---

# Scanning with nmap

> After this lesson you can discover hosts and open ports on a network you own, identify services and versions, and read a scan result without guessing.

## 1. Concept

A **port scan** asks each port on a host "are you open?" and listens to the reply. **nmap** automates this: it finds live hosts, learns which ports accept connections, and fingerprints the service behind each one. Earlier lessons showed what a packet and a TCP handshake look like (05); a scan is just many handshakes, read in bulk.

Analogy: walking a corridor and trying each door handle — locked (closed), open (open), or no answer at all (filtered, usually a firewall). nmap tries every handle fast and writes down what it found.

New terms (→ `01-docs/GLOSSARY.md`): **host discovery**, **port state (open/closed/filtered)**, **SYN scan**, **service/version detection**, **NSE**.

## 2. Why it matters

- **Defender's view:** scanning your *own* network is how you find the service nobody remembered leaving on. Your scan result is the attacker's starting map — know it before they do.
- **Attacker's view:** enumeration begins here; the open ports decide everything that follows (web, SMB, SSH, databases).

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `nmap -sn 192.168.56.0/24` | Host discovery (ping sweep): who is up |
| `nmap 192.168.56.10` | Default scan: top 1000 TCP ports |
| `sudo nmap -sS 192.168.56.10` | SYN ("half-open") scan — fast, needs root |
| `nmap -p- 192.168.56.10` | All 65535 TCP ports |
| `nmap -sV -sC 192.168.56.10` | Service/version detection + default scripts |
| `nmap --top-ports 20 192.168.56.10` | Just the 20 most common ports |
| `sudo nmap -sU --top-ports 20 192.168.56.10` | UDP scan (slower) |
| `nmap -oN out.txt 192.168.56.10` | Save normal output to a file |

**Flags that matter:** `-sS` SYN scan (default with root; stealthier/faster than a full connect), `-sT` full connect (no root needed), `-Pn` skip host discovery (treat host as up), `-p` choose ports, `-sV` version detection, `-sC` run default NSE scripts, `-oN/-oG/-oX` save output.

## 4. Demonstration

*Illustrative — run against your own lab host or `scanme.nmap.org` (which nmap's authors permit for testing).* Discover live hosts, then scan one:

```bash
nmap -sn 192.168.56.0/24
```

```text
Nmap scan report for 192.168.56.10
Host is up (0.00042s latency).
```

```bash
sudo nmap -sS -sV -p- 192.168.56.10 -oN scan.txt
```

```text
PORT    STATE SERVICE VERSION
22/tcp  open  ssh     OpenSSH 8.9p1 Ubuntu
80/tcp  open  http    Apache httpd 2.4.52
445/tcp open  microsoft-ds Samba smbd 4.x
```

What to notice:

- **STATE** is the key column: `open` accepts connections, `closed` replies but nothing listens, `filtered` means no reply (a firewall dropped it).
- **VERSION** (`-sV`) is the real prize — "OpenSSH 8.9" or "Apache 2.4.52" is what you research next.
- A full-port scan (`-p-`) catches services on odd ports a top-1000 scan misses. Do a fast top-ports scan first, then `-p-` in the background.

## 5. Hands-on practice

Target: *your own machine, your own lab subnet, or `scanme.nmap.org` only.*

1. `nmap -sn` your lab subnet (or `127.0.0.1/32`); note which hosts are up.
2. Default-scan one host; note the open ports.
3. Run `-p-` on it; did any ports appear that the default scan missed?
4. Add `-sV -sC`; record the service versions.
5. Save one scan with `-oN` and read the file. Capture the scan in Wireshark (lesson 05) and watch the SYN packets — tie the two lessons together.

## 6. Verification

- [ ] I discovered live hosts without scanning every port.
- [ ] I can explain open vs closed vs filtered.
- [ ] I identified at least one service version.
- [ ] I saved and re-read a scan file.

## 7. Check yourself

1. What is the difference between a closed and a filtered port?
2. Why does `-sS` need root, and what does `-sT` do instead?
3. Why run `-p-` when the default scan already found open ports?
4. Which flag gives you service versions, and why does that matter most?

(Answers at the bottom.)

## 8. Ethics and safety note

Scanning a network you do not own can be unlawful and is treated as hostile. Only scan your own machine, your own lab subnet, or hosts that explicitly permit it (`scanme.nmap.org`). Never scan a real organisation without written authorization. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save scan files to `03-networking/labs/`. The deeper enumeration workflow (per-service) continues in `06-red-team/01-recon/`. Commit:

```bash
git add -A && git commit -m "networking: add lesson 06 (scanning with nmap)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| "0 hosts up" but host is up | ICMP/ping blocked | Add `-Pn` to skip host discovery |
| Scan very slow | `-p-` or UDP, or rate limits | Top-ports first; `-p-` in the background; `-T4` on your own lab |
| `-sS` permission error | SYN scan needs root | `sudo`, or use `-sT` (connect scan) |
| No versions shown | `-sV` not used | Add `-sV` (and `-sC` for scripts) |

## Further reading

- `man nmap`; the official Nmap book (free online); `06-red-team/01-recon/04-nmap-and-scanning.md`.

## Answers

1. Closed replies (RST) but nothing is listening; filtered gives no reply at all, usually because a firewall dropped the probe.
2. `-sS` crafts raw SYN packets, which needs root; `-sT` uses the OS to make a full TCP connection and needs no special privilege.
3. The default scan only covers the top 1000 ports; `-p-` checks all 65535 and finds services hidden on unusual ports.
4. `-sV`; the exact service and version is what you research for misconfigurations and known vulnerabilities next.
