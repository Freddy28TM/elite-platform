---
title: How Networks Work
status: draft
level: beginner
time: 60 min
created: 2026-11-22
prerequisites: [02-linux/rhcsa-study/02-shell-and-command-line]
tools: [ip, ping, ss, tracepath]
lab-safe: yes
---

# How Networks Work

> After this lesson you can explain the layers of a network, say what happens when you open a website, and read your own machine's network settings.

## 1. Concept

A network is computers agreeing on **rules for sending data**. Those rules are split into **layers**, each with one job. Each layer only talks to the layer above and below it.

Analogy: posting a parcel. You write a letter (application), put it in an envelope with an address (network), a courier van carries it along roads (link). Nobody on the road reads the letter.

The **TCP/IP model** has four layers:

| Layer | Job | Examples | Unit of data |
|-------|-----|----------|--------------|
| Application | What the programs say to each other | HTTP, DNS, SSH | message |
| Transport | Delivers data to the right program, reliably or not | TCP, UDP (ports) | segment / datagram |
| Internet | Finds a path between machines | IP, ICMP (IP addresses) | packet |
| Link | Moves bits across one local hop | Ethernet, Wi-Fi (MAC addresses) | frame |

(The older **OSI model** splits this into seven layers. You will meet both names. The idea is the same.)

**Encapsulation:** as data goes down the layers, each layer wraps it with its own header, like envelopes inside envelopes. The receiver unwraps them in reverse.

Three addresses to keep apart:

- **MAC address:** identifies a network card on the *local* link.
- **IP address:** identifies a machine across networks.
- **Port:** identifies a *program* on that machine (for example 80 for web, 22 for SSH).

## 2. Why it matters

- **Defender's view:** you can only monitor, filter, or segment traffic if you know which layer an event happens at. A firewall rule about a port is a layer 4 decision; blocking an IP is layer 3.
- **Attacker's view:** every attack lives at some layer: ARP spoofing (link), port scanning (transport), SQL injection (application). Knowing the layer tells you what the defender can see.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `ip -br addr` | Short list of interfaces and their IP addresses |
| `ip route` | Show where traffic goes (the default gateway) |
| `ip neigh` | Show known neighbors (IP to MAC on your local link) |
| `ping -c 3 HOST` | Send 3 ICMP echo requests; tests reachability and delay |
| `tracepath HOST` | Show each hop on the way to a host |
| `ss -tuln` | List listening TCP/UDP ports on this machine |
| `hostname -I` | Print this machine's IP addresses |

`ss` flags: `-t` TCP, `-u` UDP, `-l` listening only, `-n` show numbers instead of names.

## 4. Demonstration

**Step 1. Your interfaces.** Output is *illustrative*; yours will differ.

```bash
ip -br addr
```

```text
lo               UNKNOWN        127.0.0.1/8 ::1/128
wlan0            UP             192.168.100.9/24
```

`lo` is the loopback: a machine talking to itself (`127.0.0.1`). `wlan0` (or `eth0`) is your real connection. `/24` is the network size; the next lesson explains it.

**Step 2. Your gateway.**

```bash
ip route
```

```text
default via 192.168.100.1 dev wlan0
192.168.100.0/24 dev wlan0 proto kernel scope link src 192.168.100.9
```

`default via 192.168.100.1` means: anything not on my local network goes to the router at `192.168.100.1`.

**Step 3. Reachability.**

```bash
ping -c 3 127.0.0.1
ping -c 3 "$(ip route | awk '/default/ {print $3}')"
```

The first tests your own network stack. The second pings your router. If the first works and the second does not, the problem is between you and the router (Wi-Fi, cable, router).

**Step 4. Who is listening on this machine?**

```bash
ss -tuln
```

```text
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:Port
tcp   LISTEN 0      128        127.0.0.1:631        0.0.0.0:*
```

`127.0.0.1:631` means a service listening **only for local connections**. `0.0.0.0:PORT` would mean listening on every interface, which is exposed to your network.

## 5. Hands-on practice

Target: your own machine and your own router only.

1. Run `ip -br addr` and write down your IP address and interface name.
2. Run `ip route` and write down your default gateway.
3. Ping the gateway and note the average time.
4. Run `tracepath example.com`. Count the hops. Note where the delay jumps.
5. Run `ss -tuln`. For each line, decide: is it only local (`127.0.0.1`) or exposed (`0.0.0.0` or your LAN address)? Write down any you do not recognize.
6. Draw one diagram on paper: your machine, your gateway, and the internet, labelled with the addresses you found.

## 6. Verification

- [ ] I can name the four TCP/IP layers and one protocol for each.
- [ ] I found my IP address, gateway, and interface name.
- [ ] I can explain the difference between `127.0.0.1` and `0.0.0.0` in `ss` output.
- [ ] I saved my output in `03-networking/labs/01-my-network.md`.

## 7. Check yourself

1. At which layer does a port number live?
2. What does a default gateway do?
3. Which address identifies a network card on the local link: MAC, IP, or port?
4. `ss -tuln` shows `0.0.0.0:22`. Who can try to connect to that service?
5. During encapsulation, which layer adds its header first when you send a web request?

## 8. Ethics and safety note

`ping` and `tracepath` to a public site such as `example.com` are normal. Do not ping-sweep or scan networks you do not own. Listing your own listening ports is always safe.

## 9. Documentation

Save your answers and outputs, then commit:

```bash
mkdir -p 03-networking/labs && nano 03-networking/labs/01-my-network.md
git add -A && git commit -m "networking: complete lesson 01 how networks work"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `ip: command not found` | Minimal system | `sudo apt-get install -y iproute2` |
| `tracepath` shows `no reply` hops | Routers that ignore probes | Normal; read the hops that do answer |
| `ping` shows 100% loss | No connection or ICMP blocked | Check `ip route`; try the gateway first |

## Further reading

- `man ip`, `man ss`
- RFC 1122 (the TCP/IP host requirements) for the formal model

## Answers

1. **Transport (layer 4).**
2. It forwards traffic for any destination that is not on your local network.
3. **MAC address.**
4. Any machine that can reach yours on the network, so confirm the service is meant to be exposed and is protected.
5. **Application first.** It creates the message; transport, internet, and link then wrap it in that order.
