# CONTINUE — Handoff File

**Last updated:** 2026-10-16 (night)
**Student:** Fredrick (Parrot OS 7.4 "echo", Debian 13.6)
**Repo:** ~/cybersecurity/elite-platform/06-red-team/
**Pace:** Full-time, 8-week OSCP sprint
**Started:** 2026-10-15

---

## Where We Are

**Phase:** Week 1, Day 3 — First exploitation
**Status:** Lab working, VM reachable, scan complete. Ready to attack.
**Current task:** Rooted 3 ways. Next: UnrealIRCd 6667 backdoor or ProFTPD 2121 RCE.

---

## Environment

| Component | Value |
|---|---|
| Host OS | Parrot Security 7.4 "echo" (Debian 13.6) |
| Hypervisor | KVM/QEMU + virt-manager |
| Lab network | labnet — 192.168.56.0/24 (isolated, no NAT) |
| Bridge | virbr1, host IP 192.168.56.1 |
| DHCP range | 192.168.56.100 to 192.168.56.200 |
| VM storage pool | data-pool -> /data/libvirt-images |
| Swap | 4 GB on /data/swapfile |
| Real network | 192.168.100.26 (WiFi wlp1s0) |
| VNC viewer | TigerVNC (vncviewer 127.0.0.1:5900) |

---

## VMs

| Name | Disk | IP | State | Purpose |
|---|---|---|---|---|
| metasploitable2 | /data/libvirt-images/metasploitable2.qcow2 | 192.168.56.141 | Running | First victim |

- **NIC:** rtl8139 (Realtek) — e1000 caused driver failure on old kernel
- **MAC:** 00:0c:29:fa:dd:2a (original VMware MAC)
- **Console login:** msfadmin / msfadmin
- **Autostart:** disabled — start manually with: `sudo virsh start metasploitable2`

---

## Completed Lessons (01-recon/)

1. 01-what-is-a-network.md — IPs, subnets, routers
2. 02-ports-and-protocols.md — ports, TCP/UDP, handshake
3. 03-packets-and-firewalls.md — packets, NAT, firewalls, port states
4. 04-nmap-and-scanning.md — Nmap scan types, workflow
5. 05-common-services.md — FTP, SSH, HTTP, SMB, DNS, MySQL, RDP
6. 06-key-terminology.md — scan vs search vs enumerate vs exploit

---

## Teaching Style Agreement

- **Hybrid:** lessons + tasks + build-as-you-learn
- **Hint ladder:** nudge first, walkthrough only if stuck >30 min
- **Include Python** where it fits
- **One step at a time** — confirm before moving on
- **No copying** — student answers in own words
- **No assumptions** — teach from zero, explain everything
- **Guide step by step** — no dumping multiple commands at once

---

## Fixes Applied (Metasploitable 2 on KVM)

### Problem 1: VM booted but had no network
**Cause:** e1000 NIC model not supported by Metasploitable's 2.6.24 kernel (2008-era)
**Fix:** Changed NIC model to rtl8139 in `sudo virsh edit metasploitable2`

### Problem 2: VM had no IP
**Cause:** labnet network had no DHCP range configured
**Fix:** Added DHCP range to labnet XML:
<dhcp> <range start='192.168.56.100' end='192.168.56.200'/> </dhcp> ```
Problem 3: MAC mismatch

Cause: VM expects specific MAC for eth0
Fix: Set VM MAC to 00:0c:29:fa:dd:2a
Problem 4: virt-viewer wouldn't connect

Fix: Installed tigervnc-viewer, use vncviewer 127.0.0.1:5900
Known Issue — Network Flakiness

Symptom: VM shows IP in console, host can't reach it (Destination Host Unreachable).
Fix (works every time):
bash

sudo virsh destroy metasploitable2
sleep 3
sudo virsh net-destroy labnet
sleep 3
sudo virsh net-start labnet
sleep 3
sudo virsh start metasploitable2
sleep 90
sudo virsh net-dhcp-leases labnet
sudo nmap -sn 192.168.56.0/24

Key Commands — Quick Reference
Start / Stop Lab
bash

sudo virsh net-start labnet
sudo virsh start metasploitable2
sudo virsh destroy metasploitable2
sudo virsh list --all

Get VM IP
bash

sudo virsh net-dhcp-leases labnet

Open Console
bash

vncviewer 127.0.0.1:5900

Login: msfadmin / msfadmin
Check Network
bash

sudo virsh net-list --all
sudo virsh net-dumpxml labnet

Scan Results — Metasploitable 2 @ 192.168.56.141

Scan files: 12-labs/metasploitable2/scans/allports.* and detail.*
Open Ports & Services
Port	Service	Version
21	FTP	vsftpd 2.3.4 — BACKDOOR (CVE-2011-2523)
22	SSH	OpenSSH 4.7p1
23	Telnet	Linux telnetd
25	SMTP	Postfix smtpd (SSLv2 enabled)
53	DNS	ISC BIND 9.4.2
80	HTTP	Apache 2.2.8 with DAV
111	rpcbind	NFS (mountd, nlockmgr)
139/445	SMB	Samba 3.0.20-Debian
3306	MySQL	5.0.51a-3ubuntu5
5900	VNC	Protocol 3.3
Attack Targets (Priority Order)

    vsftpd 2.3.4 backdoor — port 21 — easiest win

    Anonymous FTP allowed — port 21

    Samba 3.0.20 — likely has known RCE

    Apache 2.2.8 — DVWA, Mutillidae, phpMyAdmin

    MySQL 5.0.51a — try root with no password

    DNS BIND 9.4.2 — try zone transfer

Next Immediate Steps

    Attack vsftpd 2.3.4 backdoor on port 21
    bash

    searchsploit vsftpd 2.3.4

    If that works, get root shell, grab proof

    Document writeup in 12-labs/metasploitable2/writeup.md

    Move to Samba 3.0.20 exploitation (another easy win)

    Then Apache web apps (DVWA, Mutillidae, phpMyAdmin)

Notes on Domain Names -> IP Addresses

    DNS translates names to IPs

    dig <domain> — get IP from name

    dig -x <ip> — get name from IP

    nslookup / host — alternatives

    For OSCP: add hostnames to /etc/hosts for convenience
    bash

    echo "192.168.56.141  metasploitable.localdomain" | sudo tee -a /etc/hosts

Progress Snapshot
Week	Topic	Status
1	Foundations, Networking, First Box	IN PROGRESS
2	Web Attacks	Not started
3	Linux PrivEsc	Not started
4	Windows PrivEsc	Not started
5	AD Part 1	Not started
6	AD Part 2	Not started
7	Pivoting + Pro Lab	Not started
8	Mock Exams	Not started

    Boxes rooted: 0

    Lessons completed: 6

    Infrastructure: Complete

    Next milestone: First exploit

Notes for New Chat

When resuming, tell the assistant:

    Resuming red team OSCP training. Working dir: ~/cybersecurity/elite-platform/06-red-team.
    Here is my CONTINUE.md: [paste this file]
    Most recent command output: [paste last terminal output]

The assistant should:

    Read lessons in 01-recon/

    Check VM state: sudo virsh list --all

    Get VM IP: sudo virsh net-dhcp-leases labnet

    Continue from "Next Immediate Steps"
    