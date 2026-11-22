# Lesson 2 — Ports, Protocols, and Ping

## Recap From Lesson 1

- Every device needs an **IP address** and **subnet mask**
- Same network = first 3 numbers match (with /24)
- Different network = needs a **router**

Now we go one level deeper: **how does data actually get delivered to the right program on a device?**

---

## The Problem: One IP, Many Services

Your Parrot machine has **one IP** on the lab network: `192.168.56.1`.

But it runs **many services at once**:
- SSH (if enabled)
- HTTP server (if you start one)
- Your browser
- Your terminal
- Background daemons

When a packet arrives at `192.168.56.1`, **which service should get it?**

**Answer: ports.**

---

## What Is a Port?

A **port** is a number (0–65535) that identifies **which service** on a device should receive the data.

Think of it like an apartment building:
- **IP address** = the building's street address (`192.168.56.1`)
- **Port** = the apartment number (`22`, `80`, `443`, `3306`)

The mail carrier (network) delivers to the building.
The apartment number (port) says which door the letter goes to.

---

## The IP + Port Combination

Every network connection is identified by **IP + Port**:
192.168.56.1:22 ← SSH on Parrot
192.168.56.1:80 ← HTTP on Parrot
192.168.56.1:443 ← HTTPS on Parrot

A **service listens on a port**. A **client connects to that port**.

---

## Common Ports You Must Memorize

These are the ports you'll see on almost every target:

| Port | Protocol | What it is |
|---|---|---|
| **21** | FTP | File transfer |
| **22** | SSH | Secure shell (Linux remote login) |
| **23** | Telnet | Old remote login (plaintext!) |
| **25** | SMTP | Sending email |
| **53** | DNS | Domain name resolution |
| **80** | HTTP | Web (unencrypted) |
| **110** | POP3 | Receiving email |
| **139** | NetBIOS | Windows file sharing (old) |
| **143** | IMAP | Email |
| **443** | HTTPS | Web (encrypted) |
| **445** | SMB | Windows file sharing |
| **3306** | MySQL | Database |
| **3389** | RDP | Windows remote desktop |
| **8080** | HTTP-alt | Web (alternative) |

**Why this matters:** When you scan a target, you see open ports. Each port tells you **what service is running** — and therefore **what you can attack**.

- Port 80 open → maybe a web app with SQLi
- Port 445 open → maybe SMB misconfiguration
- Port 22 open → maybe weak SSH creds

---

## TCP vs UDP — The Two Ways Data Travels

There are two main protocols for sending data over IP:

### TCP (Transmission Control Protocol)
- **Connection-oriented** — establishes a connection first
- **Reliable** — guarantees delivery, retransmits lost packets
- **Slower** but safer
- Used by: HTTP, HTTPS, SSH, FTP, SMB, RDP, MySQL

### UDP (User Datagram Protocol)
- **Connectionless** — just fires packets, no handshake
- **Unreliable** — no guarantee of delivery
- **Faster** but riskier
- Used by: DNS, DHCP, SNMP, VoIP, streaming

**For red teaming:** Most attacks target **TCP** services. But UDP services (especially DNS on port 53, SNMP on 161) are also attackable and often forgotten by defenders.

---

## TCP Three-Way Handshake (Important)

Before two devices can talk over TCP, they do a **three-step greeting**:

Client → Server: SYN ("Can we talk?")
Server → Client: SYN-ACK ("Yes, let's talk")
Client → Server: ACK ("Great, let's go")

After this, data flows.

**Why it matters:** When you scan a port with Nmap, you're essentially doing this handshake (or a partial version of it). If the port responds with SYN-ACK, it's **open**. If it responds with RST, it's **closed**. If nothing, it's **filtered** (firewall).

---

## What Does `ping` Do?

`ping` uses **ICMP** (Internet Control Message Protocol) — a different protocol from TCP/UDP.

It does **NOT** use ports. It's a simple "are you alive?" check.
You → Target: ICMP Echo Request ("Are you there?")
Target → You: ICMP Echo Reply ("Yes, I'm here")

**Important:** Many firewalls block ICMP. So if `ping` fails, it **doesn't** mean the target is down — it might just be blocking pings. Always confirm with a port scan.

---

## Summary

1. **Ports** identify which service gets the data (0–65535)
2. **IP + Port** = a specific service on a specific device
3. **TCP** = reliable, connection-based (most attacks)
4. **UDP** = fast, connectionless (some attacks)
5. **TCP handshake** = SYN → SYN-ACK → ACK
6. **Ping** uses ICMP, not TCP/UDP — and doesn't use ports
7. **Open port** = a service you can potentially attack

---

## Key Terms

| Term | Meaning |
|---|---|
| **Port** | Number identifying a service (0–65535) |
| **TCP** | Reliable, connection-based protocol |
| **UDP** | Fast, connectionless protocol |
| **ICMP** | Protocol used by ping (no ports) |
| **SYN/ACK/RST** | TCP handshake packets |
| **Listening** | A service waiting for connections on a port |
| **Open port** | A port where a service is listening |

---

## Check Your Understanding — Model Answers

### Q1. What is a port, and why do we need it?

**Answer:** A port is a number (0–65535) that identifies **which service** on a device should receive the data.

We need it because a single device (one IP) runs **many services at once**. The IP gets the data to the device; the port gets it to the correct service (web server, SSH, database, etc.).

Analogy: IP = building address, port = apartment number.

---

### Q2. What is the difference between TCP and UDP?

**Answer:**

**TCP:**
- Connection-oriented (establishes a connection first)
- Reliable (guarantees delivery, retransmits lost packets)
- Slower
- Used by HTTP, HTTPS, SSH, FTP, SMB, RDP

**UDP:**
- Connectionless (no handshake)
- Unreliable (no delivery guarantee)
- Faster
- Used by DNS, DHCP, SNMP, streaming

In red teaming: most attacks target TCP services, but UDP services (like SNMP) are also exploitable and often overlooked.

---

### Q3. What are three ports every red teamer should know, and what runs on them?

**Answer:** (Any three of these)

- **Port 22 — SSH** — Linux remote login
- **Port 80 — HTTP** — unencrypted web
- **Port 443 — HTTPS** — encrypted web
- **Port 445 — SMB** — Windows file sharing
- **Port 3389 — RDP** — Windows remote desktop
- **Port 3306 — MySQL** — database

Knowing these tells you what's likely running on a target just from a port scan.

---

### Q4. Does `ping` use a port? Why or why not?

**Answer:** **No.** `ping` uses **ICMP**, not TCP or UDP.

ICMP is a separate protocol that does **not use ports**. It just sends an "Echo Request" and waits for an "Echo Reply" — a simple alive-check.

This is also why ping can fail even when the target is up: firewalls often block ICMP but allow TCP traffic.

---

### Q5. What happens during the TCP three-way handshake?

**Answer:** Three steps:

1. **Client → Server: SYN** — "Can we talk?"
2. **Server → Client: SYN-ACK** — "Yes, let's talk"
3. **Client → Server: ACK** — "Great, let's go"

After this, the connection is established and data flows.

When you port-scan with Nmap, you're triggering (or simulating) this handshake to determine if ports are **open** (SYN-ACK), **closed** (RST), or **filtered** (no response).
