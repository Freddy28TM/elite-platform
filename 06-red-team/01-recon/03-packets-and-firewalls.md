# Lesson 3 — Packets, NAT, and Firewalls

## Recap So Far

- **Lesson 1:** IP + subnet mask decide if two devices are on the same network
- **Lesson 2:** Ports identify services; TCP is reliable, UDP is fast; ping uses ICMP

Now: **how does data actually move**, and **why can't your lab VMs reach the internet?**

---

## What Is a Packet?

When you send data (a web request, a ping, an SSH login), it doesn't travel as one giant blob. It gets **chopped into small pieces called packets**.

Each packet contains:
1. **Headers** — addressing info (where it came from, where it's going, which port)
2. **Payload** — the actual data being sent

A packet's header is like an envelope:
- **Source IP** — who sent it
- **Destination IP** — where it's going
- **Source Port** — which service on the sender
- **Destination Port** — which service on the receiver
- **Protocol** — TCP / UDP / ICMP
- Plus flags, sequence numbers, checksums, etc.

---

## Encapsulation — Packets Inside Frames

Here's where it gets interesting. A **packet** (IP layer) doesn't travel alone. It's wrapped inside a **frame** (Ethernet layer) for the actual physical trip.

Think of it like Russian dolls:

─────────────────────────────────────┐
│ Ethernet Frame │
│ ┌────────────────────────────────┐ │
│ │ IP Packet │ │
│ │ ┌───────────────────────────┐ │ │
│ │ │ TCP/UDP/ICMP segment │ │ │
│ │ │ ┌─────────────────────┐ │ │ │
│ │ │ │ Your data (payload) │ │ │ │
│ │ │ └─────────────────────┘ │ │ │
│ │ └───────────────────────────┘ │ │
│ └────────────────────────────────┘ │
└─────────────────────────────────────┘
text

**Why this matters:** When you sniff traffic (with Wireshark or tcpdump), you'll see this layered structure. Understanding it helps you read captures.

### The Layers (OSI Model, Simplified)

| Layer | What it is | Example |
|---|---|---|
| **Layer 2 — Data Link** | Physical addressing | MAC address, Ethernet frame |
| **Layer 3 — Network** | Logical addressing | IP address, packet |
| **Layer 4 — Transport** | Ports, reliability | TCP, UDP |
| **Layer 7 — Application** | Actual data | HTTP, SSH, DNS |

**Red team relevance:** Attacks happen at different layers:
- Layer 2: ARP spoofing, MAC flooding
- Layer 3: IP spoofing, ICMP attacks
- Layer 4: Port scanning, SYN floods
- Layer 7: SQLi, XSS, web attacks

---

## ARP — The Bridge Between IP and MAC

You know IP addresses (Layer 3). But the actual physical network (Layer 2) uses **MAC addresses** — hardware IDs burned into network cards.

**How does your machine know the MAC of a destination IP?**

**ARP (Address Resolution Protocol).**

When your machine wants to send a packet to `192.168.56.50`:
1. It checks its **ARP cache** for that IP
2. If not found, it **broadcasts**: "Who has `192.168.56.50`? Tell me your MAC!"
3. The target replies with its MAC
4. Your machine caches this and sends the frame

**Red team relevance:** ARP has no authentication. You can **lie** about your MAC — that's ARP spoofing, used for man-in-the-middle attacks.

---

## NAT — Why Your Lab VMs Can't Reach the Internet

**NAT (Network Address Translation)** is how your home router shares **one public IP** among **many private devices**.

### Without NAT
Every device would need its own public IP — but there aren't enough IPv4 addresses for that.

### With NAT
Your router:
- Assigns private IPs (`192.168.100.x`, `192.168.56.x`, etc.) to your devices
- **Translates** their traffic to its own public IP when it leaves
- **Translates back** when replies come in

Your laptop (192.168.100.26) → Router (public IP 203.x.x.x) → Internet
↑ ↓
private IP public IP
text

### Why This Matters for Your Lab

Your `labnet` (`192.168.56.0/24`) has **NO NAT rules** (we verified this earlier). That means:
- VMs on `labnet` **cannot reach the internet**
- The internet **cannot reach** VMs on `labnet`
- Only your Parrot host can talk to them (since it has `192.168.56.1`)

**This is exactly what we want.** Your vulnerable VMs stay isolated. No accidental exposure.

---

## Firewalls — How Ports Get Blocked

A **firewall** is a filter that decides which packets are allowed and which are dropped.

Firewalls work by rules like:
- "Allow TCP port 80 from anywhere"
- "Block all ICMP"
- "Allow SSH only from 192.168.56.0/24"

### Types of Firewalls

| Type | What it does |
|---|---|
| **Packet filter** | Looks at IP + port; allows or blocks |
| **Stateful** | Tracks connections; smarter about what to allow |
| **Application (Layer 7)** | Understands HTTP, SSH, etc.; can block specific patterns |
| **Host-based** | Runs on a single machine (e.g., `iptables`, Windows Firewall) |
| **Network-based** | Protects the whole network (e.g., pfSense, Cisco ASA) |

### Why This Matters for Port Scanning

When Nmap scans a port, it sees **three possible states**:

| State | Meaning |
|---|---|
| **Open** | A service is listening — you can connect |
| **Closed** | No service, but the port is reachable (host sends RST) |
| **Filtered** | A firewall is silently dropping the packet (no response) |

**"Filtered" is the most frustrating** — you don't know if the port is open or closed behind the firewall. You have to try harder (different scan types, fragmentation, etc.).

---

## Port States in Detail

### Open
- Full TCP handshake works
- A service is running
- **Attack surface**

### Closed
- RST packet returned
- No service, but host is alive
- Not useful for attack (yet)

### Filtered
- No response at all
- Firewall is dropping packets silently
- Could be open or closed behind the firewall
- Requires evasion techniques to probe

---

## Summary

1. Data travels as **packets** — each has headers (addressing) + payload
2. Packets are wrapped in **frames** — Ethernet frame carries IP packet carries TCP segment
3. **ARP** resolves IP → MAC (and is vulnerable to spoofing)
4. **NAT** translates private IPs → public IP for internet access
5. Your **labnet has no NAT** → VMs stay isolated
6. **Firewalls** filter packets by IP, port, and more
7. Port states: **open**, **closed**, **filtered**

---

## Key Terms

| Term | Meaning |
|---|---|
| **Packet** | Small piece of data with headers + payload |
| **Frame** | Layer 2 wrapper (Ethernet) around an IP packet |
| **Encapsulation** | Nesting of layers (frame > packet > segment > data) |
| **ARP** | Maps IP addresses to MAC addresses |
| **MAC address** | Physical hardware ID |
| **NAT** | Translates private ↔ public IPs |
| **Firewall** | Filter for network traffic |
| **Filtered** | Port state where firewall silently drops packets |

---

## Check Your Understanding

Answer these in your own words (no looking back — it's fine to say "I don't know"):

1. What is a packet, and what two parts does it have?
2. What is encapsulation? Give an example of two layers nested.
3. What does ARP do, and why is it attackable?
4. What is NAT, and why do we want our lab VMs to NOT have it?
5. What are the three port states Nmap can report, and what does each mean?

## Model Answers (My Own Understanding)

### Q1. What is a packet, and what two parts does it have?

A packet is a small piece of data that gets sent over the network. It has two parts:
- **Headers** — addressing info (source/destination IP, ports, protocol)
- **Payload** — the actual data being sent

### Q2. What is encapsulation? Give an example of two layers nested.

Encapsulation is the process of wrapping data in layers as it travels. A packet is wrapped inside an Ethernet frame for the physical trip.

Example: an IP packet is inside an Ethernet frame.

### Q3. What does ARP do, and why is it attackable?

ARP (Address Resolution Protocol) finds the MAC address that belongs to an IP address. When a machine needs to send data to an IP, it broadcasts "Who has this IP?" and gets back a MAC address.

It's attackable because ARP has no authentication — anyone can lie about their MAC and pretend to be another device. That's ARP spoofing, used for man-in-the-middle attacks.

### Q4. What is NAT, and why do we want our lab VMs to NOT have it?

NAT (Network Address Translation) is how a router shares one public IP across multiple devices. It translates private IPs to public IPs on the way out, and back on the way in.

We don't want our lab VMs to have NAT because it would expose them to the internet. Our vulnerable VMs should stay isolated and local-only — no accidental exposure to the outside world.

### Q5. What are the three port states Nmap can report, and what does each mean?

- **Open** — a service is running and I can connect to it
- **Closed** — no service, but the host is alive (responds with RST)
- **Filtered** — no response at all; a firewall is silently dropping packets. I don't know whether the port is open or closed behind it, so I have to try harder scan types.
