---
title: Pivoting Concepts (Port Forward vs SOCKS)
status: draft
level: intermediate
time: 60 min
created: 2026-12-20
prerequisites: [03-exploitation/03-reverse-and-bind-shells]
tools: [ip, netstat, ss]
lab-safe: yes
---

# Lesson 08.01 — Pivoting Concepts (Port Forward vs SOCKS)

> After this lesson you can explain why you need to pivot, identify a dual-homed host, and choose between a single port forward and a full SOCKS proxy.

## 1. Concept

A **pivot** host sits on two networks — the one you can reach and one you can't ("dual-homed"). By routing traffic through it, you attack the hidden subnet as if you were local. Two shapes:

- **Port forwarding:** tunnel *one* port from the hidden network to your box. Simple, precise.
- **SOCKS proxy:** route *any* tool at *any* host/port in the hidden network through the pivot. Flexible — the usual choice once you have a foothold.

Analogy: a port forward is a single pipe to one specific faucet; a SOCKS proxy is plumbing your whole house into the building next door.

New terms (→ `GLOSSARY.md`): **pivot/dual-homed host**, **local vs remote port forward**, **SOCKS proxy**, **proxychains**.

## 2. Why it matters

- **Defender's view:** segmentation exists to contain exactly this; detecting pivots means watching for a workstation suddenly talking to servers it never should (east-west traffic).
- **Attacker's view:** the exam and real engagements have unreachable subnets behind the first box; without pivoting you simply can't attack them.

## 3. Essential discovery commands (on the pivot)

| Command | What it reveals |
|---------|--------------|
| `ip a` / `ifconfig` | Extra NICs / second subnet |
| `ip route` / `route print` | Routes to other networks |
| `arp -a` | Neighbors on the other subnet |
| `cat /etc/hosts` | Named internal hosts |
| `ss -tulpn` / `netstat -ano` | Services bound to internal interfaces |
| `for i in $(seq 1 254); do ping -c1 -W1 10.10.20.$i; done` | Sweep the hidden subnet |

## 4. Demonstration

You compromised `WS01` (`192.168.56.11`). On it:

```bash
ip a
```

```text
eth0: 192.168.56.11/24      ← the network you came from
eth1: 10.10.20.5/24         ← a second network you CANNOT reach directly
```

```bash
ip route
```

```text
10.10.20.0/24 dev eth1      ← WS01 can reach 10.10.20.x; you can't
```

Decision:

- Need just RDP (3389) to one internal host → a **port forward** of 3389 is enough.
- Want to nmap the whole `10.10.20.0/24` and hit many services → set up a **SOCKS proxy** and run tools through `proxychains` (Lesson 08.02/08.03).

What to notice: *first confirm the second network exists* (`ip a`, `ip route`, `arp`). Pivoting is pointless until you've proven the pivot is dual-homed and found live hosts behind it.

## 5. Hands-on practice

Target: *your lab, with a dual-homed pivot host.*

1. On the pivot, enumerate interfaces and routes; identify the hidden subnet.
2. Confirm you can't reach the hidden subnet directly from your attacker box.
3. Ping-sweep the hidden subnet *from the pivot*; list live hosts.
4. For a specific goal (one service), note whether a port forward suffices.
5. For broad access, note that you'll build a SOCKS proxy next.

## 6. Verification

- [ ] I identified a dual-homed pivot (two subnets).
- [ ] I confirmed the hidden subnet is unreachable directly.
- [ ] I enumerated live hosts behind the pivot.
- [ ] I can justify port forward vs SOCKS for a given goal.

## 7. Check yourself

1. What makes a host usable as a pivot?
2. When is a single port forward enough, and when do you want SOCKS?
3. How do you discover a hidden subnet from a foothold?
4. Why won't your attacker box reach `10.10.20.0/24` directly in the demo?

(Answers at the bottom.)

## 8. Ethics and safety note

Pivoting deliberately crosses network segmentation boundaries — only within your lab or an explicitly authorized scope that includes those internal networks. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save interface/route output and the hidden-host list to `12-labs/<box>/`. Commit:

```bash
git add -A && git commit -m "redteam: add pivoting 08.01 (concepts)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| No second NIC | Not a pivot | Find another dual-homed host |
| Ping sweep silent | ICMP blocked internally | Sweep with TCP (nc/nmap via proxy later) |
| Route unclear | Minimal shell | `ip -o a`, `ip route`, `arp -an`; check `/etc/hosts` |

## Further reading

- HackTricks "Pivoting"; Ligolo-ng and chisel docs (next lessons).

## Answers

1. It's connected to two networks (dual-homed) and you control it, so it can relay your traffic to the second network.
2. A port forward when you need one specific service; SOCKS when you want many tools/hosts/ports through the pivot.
3. Enumerate interfaces/routes/ARP on the pivot and sweep the discovered subnet from there.
4. Your box has no route to it; only the pivot's second NIC is on that subnet.
