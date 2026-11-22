---
title: IPv4 Addressing and Subnetting
status: draft
level: beginner
time: 90 min
created: 2026-11-22
prerequisites: [03-networking/01-how-networks-work]
tools: [python3, ip]
lab-safe: yes
---

# IPv4 Addressing and Subnetting

> After this lesson you can read CIDR notation, work out a network's range by hand, split a network into subnets, and check your answer with a tool.

## 1. Concept

An IPv4 address is 32 bits, written as four numbers (octets), for example `192.168.1.70`. Part of it names the **network** and the rest names the **host** on that network. A **subnet mask** or **CIDR prefix** says where the split is.

`192.168.1.0/24` means the first 24 bits are the network, the last 8 bits are for hosts.

| CIDR | Mask | Host bits | Addresses | Usable hosts |
|------|------|-----------|-----------|--------------|
| /24 | 255.255.255.0 | 8 | 256 | 254 |
| /25 | 255.255.255.128 | 7 | 128 | 126 |
| /26 | 255.255.255.192 | 6 | 64 | 62 |
| /27 | 255.255.255.224 | 5 | 32 | 30 |
| /28 | 255.255.255.240 | 4 | 16 | 14 |
| /30 | 255.255.255.252 | 2 | 4 | 2 |

Rule: **addresses = 2^(host bits)**. Two are reserved in every normal subnet: the **network address** (first, all host bits 0) and the **broadcast address** (last, all host bits 1). So usable hosts = addresses minus 2.

**Private ranges** (not routed on the internet, used inside homes and companies):

| Range | CIDR |
|-------|------|
| 10.0.0.0 to 10.255.255.255 | 10.0.0.0/8 |
| 172.16.0.0 to 172.31.255.255 | 172.16.0.0/12 |
| 192.168.0.0 to 192.168.255.255 | 192.168.0.0/16 |

`127.0.0.0/8` is loopback. **NAT** on your router lets many private machines share one public address.

## 2. Why it matters

- **Defender's view:** segmentation (putting servers, users, and guests in separate subnets) limits how far an intruder can move. Firewall rules and logs are written in these ranges.
- **Attacker's view:** after landing on a machine, the first question is "what is my subnet, and what else is on it?" Scope documents also list targets as CIDR blocks, so you must read them correctly.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `ip -br addr` | Show your address and prefix |
| `python3 -c '...'` with `ipaddress` | Check subnet math (examples below) |
| `ipcalc ADDR/CIDR` | Subnet calculator (install with `sudo apt-get install -y ipcalc`) |

## 4. Demonstration

**Worked example by hand: `172.16.5.130/25`.**

1. `/25` leaves 7 host bits, so each subnet has 128 addresses.
2. Subnets in the third octet group start at 0 and 128 (steps of 128). `130` falls in the block starting at **128**.
3. Network: `172.16.5.128`. Broadcast: last address in the block, `172.16.5.255`. Usable hosts: `172.16.5.129` to `172.16.5.254`, which is 126 hosts.

**Check it with Python (real output):**

```bash
python3 - <<'EOF'
import ipaddress as i
n = i.ip_network("172.16.5.130/25", strict=False)
print(n.network_address, n.broadcast_address, n.num_addresses - 2, n.netmask)
EOF
```

```text
172.16.5.128 172.16.5.255 126 255.255.255.128
```

**Splitting a network.** Divide `192.168.1.0/24` into 4 equal subnets. Four subnets need 2 extra network bits, so the prefix grows from /24 to /26:

```bash
python3 -c 'import ipaddress as i; print([str(s) for s in i.ip_network("192.168.1.0/24").subnets(new_prefix=26)])'
```

```text
['192.168.1.0/26', '192.168.1.64/26', '192.168.1.128/26', '192.168.1.192/26']
```

**Membership test:**

```bash
python3 -c 'import ipaddress as i; print(i.ip_address("192.168.1.70") in i.ip_network("192.168.1.0/26"))'
```

```text
False
```

`.70` belongs to the second subnet (`.64/26`), not the first.

## 5. Hands-on practice

Do each by hand first, then verify with Python.

1. `192.168.10.0/24`: network, broadcast, number of usable hosts.
2. `10.0.0.0/26`: network, broadcast, number of usable hosts.
3. `172.16.5.130/25`: write the network and broadcast (the worked example, redone without looking).
4. Split `192.168.1.0/24` into 4 subnets and list them.
5. Is `192.168.1.70` inside `192.168.1.0/26`?
6. Is `172.32.0.1` a private address?
7. Look at your own address from lesson 01. Calculate your network and broadcast, then check with Python.

## 6. Verification

- [ ] I got all seven answers by hand before checking.
- [ ] I can state the formula for number of addresses and usable hosts.
- [ ] I can name the three private ranges.
- [ ] My notes are saved in `03-networking/labs/02-subnetting.md`.

## 7. Check yourself

1. How many usable hosts are in a /27?
2. What are the network and broadcast addresses of `10.0.0.0/26`?
3. Why can `192.168.0.5` not be reached directly from the internet?
4. How many bits do you borrow to split a /24 into 8 subnets, and what is the new prefix?
5. A scope document lists `203.0.113.0/28`. How many addresses may you test, at most?

## 8. Ethics and safety note

A CIDR block in a scope file is a precise list. Reading `/24` as `/16` multiplies the addresses by 256 and could put you outside your permission. Always check the arithmetic against a tool before you scan. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save the exercise and answers, then commit:

```bash
nano 03-networking/labs/02-subnetting.md
git add -A && git commit -m "networking: complete lesson 02 addressing and subnetting"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Python says `has host bits set` | Used a host address as a network | Add `strict=False` |
| My hand answer differs from the tool | Block size error | Block size = 256 minus the interesting mask octet (for /25 that is 128) |
| `ipcalc` not found | Not installed | `sudo apt-get install -y ipcalc` |

## Further reading

- RFC 1918 (private address space)
- RFC 4632 (CIDR)

## Answers

Exercises:

1. `192.168.10.0`, `192.168.10.255`, 254 hosts.
2. `10.0.0.0`, `10.0.0.63`, 62 hosts.
3. `172.16.5.128`, `172.16.5.255`.
4. `192.168.1.0/26`, `192.168.1.64/26`, `192.168.1.128/26`, `192.168.1.192/26`.
5. No. It belongs to `192.168.1.64/26`.
6. No. The private block is `172.16.0.0` to `172.31.255.255`, and `172.32.0.1` is outside it.

Check yourself:

1. 30 (32 addresses minus 2).
2. Network `10.0.0.0`, broadcast `10.0.0.63`.
3. It is in a private range that is not routed on the internet; reaching it needs NAT or a port forward set up by the network owner.
4. 3 bits (2^3 = 8). The new prefix is /27.
5. 16 addresses (a /28), of which 14 are normally usable hosts; confirm in the policy whether network and broadcast addresses count.
