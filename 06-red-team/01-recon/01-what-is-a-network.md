# Lesson 1 — What Is a Network?

## Simple Definition

A **network** is two or more devices that can talk to each other.

Your phone talking to your laptop over WiFi = a network.
Your laptop talking to a printer via cable = a network.
Your Parrot machine talking to a VM = a network.

---

## Why This Matters for Red Teaming

Every attack you will ever do involves a network:
- You send packets to a target
- The target sends packets back
- You move between machines (pivoting)

If you don't understand how devices find each other, you cannot attack them.

---

## The Two Things Every Device Needs

To be on a network, a device needs:

1. **An IP address** — like a house address. Example: `192.168.56.1`
2. **A subnet mask** — tells the device which addresses are its neighbors and which are far away. Example: `255.255.255.0`

Analogy:
- **IP address** = your house number
- **Subnet mask** = the boundary of your street

If a letter is for a house on your street, you walk it over.
If it's for another street, you give it to the post office (the router).

---

## IP Address Format

An IP address has **4 numbers** separated by dots:

192 . 168 . 56 . 1

Each number can be **0 to 255**.

Valid IPs: `10.0.0.1`, `192.168.1.100`, `172.16.5.20`
Invalid IPs: `300.1.1.1`, `192.168.1`, `192.168.1.1.1`

---

## Subnet Mask Format

Same format — 4 numbers separated by dots:

255 . 255 . 255 . 0

The most common masks you'll see:

| Mask | Shorthand | How many devices |
|---|---|---|
| `255.0.0.0` | `/8` | ~16 million |
| `255.255.0.0` | `/16` | ~65,000 |
| `255.255.255.0` | `/24` | 254 |
| `255.255.255.128` | `/25` | 126 |

For our lab, we use `/24` (`255.255.255.0`) — that means **254 devices** can be on the same network.

---

## The "Same Street" Rule (Most Important Concept)

Two devices are on the **same network** if their IPs match in the positions where the mask has `255`.

**With a `/24` mask (`255.255.255.0`):**
- First 3 numbers = NETWORK part → must match
- Last number = HOST part → identifies the specific device

**Example 1 — same network:**
- Device A: `192.168.56.1`
- Device B: `192.168.56.50`

Network parts:
- A: `192.168.56`
- B: `192.168.56`

They match → **same network** → they can talk directly.

**Example 2 — different networks:**
- Device A: `192.168.56.10`
- Device C: `192.168.100.10`

Network parts:
- A: `192.168.56`
- C: `192.168.100`

They don't match → **different networks** → they need a **router** to talk.

---

## What Is a Router?

A **router** is a device that connects two different networks.

When your computer wants to talk to something **not** on its own network, it sends the packet to the **router** (also called the **default gateway**).

The router then forwards it toward the destination.

---

## Your Parrot Machine Has Multiple Networks

Your Parrot machine is on **several networks at once**:

| Interface | IP | Which network |
|---|---|---|
| `wlp1s0` (WiFi) | `192.168.100.26` | Your home/office network |
| `virbr1` (lab) | `192.168.56.1` | Your isolated lab |
| `docker0` | `172.17.0.1` | Docker's internal network |

This means your Parrot machine can talk to:
- Your home router (`192.168.100.x`)
- Your lab VMs (`192.168.56.x`)
- Docker containers (`172.17.x.x`)

---

## Summary

1. A network = 2+ devices that can talk
2. Every device needs an **IP address** and a **subnet mask**
3. **Same network** = first 3 numbers match (with /24)
4. **Different network** = needs a **router** to talk
5. Your Parrot machine is on **multiple networks** at once

---

## Key Terms

| Term | Meaning |
|---|---|
| **IP address** | Unique number identifying a device on a network |
| **Subnet mask** | Defines which addresses are "local" |
| **Router / Gateway** | Connects different networks |
| **Interface** | A network connection point (WiFi card, Ethernet, virtual bridge) |
| **/24** | Shorthand for mask `255.255.255.0` |

---

## Check Your Understanding — Model Answers

### Q1. What two things does every device on a network need?

**Answer:** An **IP address** and a **subnet mask**.

The IP address identifies the device (like a house number).
The subnet mask tells the device which other addresses are on the same network (like the boundary of the street).

---

### Q2. Are `192.168.56.10` and `192.168.56.200` on the same network? Why?

**Answer:** **Yes.**

With a `/24` mask, the first three numbers are the network part:
- `192.168.56.10` → network = `192.168.56`
- `192.168.56.200` → network = `192.168.56`

The network parts match → same network.
The last number (`10` vs `200`) is just the host — it identifies the specific device, not the network.

---

### Q3. Are `192.168.56.10` and `192.168.100.10` on the same network? Why?

**Answer:** **No.**

With a `/24` mask, the first three numbers are the network part:
- `192.168.56.10` → network = `192.168.56`
- `192.168.100.10` → network = `192.168.100`

The third number differs (`56` vs `100`), so the network parts **do not match** → different networks.

They would need a **router** to communicate.

(Note: the last number happens to match — `.10` — but that's irrelevant. The last number is just the host part.)

---

### Q4. What is a router for?

**Answer:** A router **connects two different networks** and forwards packets between them.

When a device wants to talk to another device that is **not on its own network**, it sends the packet to the router (also called the **default gateway**). The router then passes the packet to the destination network.

Example: a router can connect `192.168.56.0/24` and `192.168.100.0/24` so devices on those networks can communicate.

---

## With a /24 Mask (255.255.255.0) — Cheat

- First 3 numbers = NETWORK part → must match to be "same network"
- Last number = HOST part → identifies the specific device

Example:
- `192.168.56.10` → network: `192.168.56` → host: `10`
- `192.168.56.200` → network: `192.168.56` → host: `200`
  → SAME network ✅

- `192.168.56.10` → network: `192.168.56`
- `192.168.100.10` → network: `192.168.100`
  → DIFFERENT networks ❌
