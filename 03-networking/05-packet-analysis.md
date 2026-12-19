---
title: Packet Analysis with tcpdump and Wireshark
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [03-networking/04-http-and-tls]
tools: [tcpdump, tshark, wireshark]
lab-safe: yes
---

# Packet Analysis with tcpdump and Wireshark

> After this lesson you can capture your own traffic, filter it, and explain a connection from its packets.

## 1. Concept

A capture is a recording of the letters passing through your own letterbox: envelopes (headers) always, and contents when they are not encrypted. A **capture filter** decides what is recorded. A **display filter** decides what is shown afterwards. They use different syntax.

## 2. Why it matters

- **Defender's view:** packets settle arguments that logs cannot.
- **Attacker's view:** unencrypted protocols reveal their contents to anyone on the path.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `tcpdump -D` | List interfaces |
| `tcpdump -i lo -nn port 8000` | Capture one port, with no name lookups |
| `tcpdump -c 20 -w FILE.pcap` | Save 20 packets |
| `tcpdump -nn -r FILE.pcap` | Read a saved file |
| `tcpdump -A` | Show contents as text |
| `tshark -r FILE -Y 'http.request'` | Apply a display filter |
| `tshark -r FILE -q -z conv,tcp` | Summarise conversations |

| Goal | Capture filter | Display filter |
|------|----------------|----------------|
| One host | `host 127.0.0.1` | `ip.addr == 127.0.0.1` |
| One port | `tcp port 443` | `tcp.port == 443` |
| New connections | `tcp[tcpflags] == tcp-syn` | `tcp.flags.syn == 1 && tcp.flags.ack == 0` |
| DNS | `port 53` | `dns` |

## 4. Demonstration

Everything stays on your machine. Terminal 1:

```bash
mkdir -p ~/netlab/www && cd ~/netlab
echo 'hello packets' > www/index.html
python3 -m http.server 8000 --bind 127.0.0.1 --directory www
```

Terminal 2:

```bash
cd ~/netlab
sudo tcpdump -i lo -nn -c 12 -w - 'tcp port 8000' > web.pcap
```

Terminal 3: `curl -s http://127.0.0.1:8000/`. If fewer than 12 packets arrive, press `Ctrl+C` in terminal 2. Then read it:

```bash
tcpdump -nn -r web.pcap
tcpdump -nn -A -r web.pcap | grep -E 'GET|HTTP/|hello'
```

Find these in order:

1. `[S]`, `[S.]`, `[.]`: the three-way handshake.
2. `[P.]`: data, first the request and then the response.
3. `[F.]`: each side closing.

In Wireshark, open the file and choose *Follow > TCP Stream*.

## 5. Hands-on practice

1. Complete the demonstration and label every packet.
2. Capture `curl -I https://example.com`. Find the server name in the TLS Client Hello, and confirm the page contents are not readable.
3. Capture a DNS lookup and match the query to its answer.
4. Connect to a closed local port and find the reset, `[R.]`.

## 6. Verification

- [ ] I can point to the handshake, data, and close.
- [ ] I can explain what HTTPS hides and what it does not.

## 7. Check yourself

1. Which filter type can you change after capturing?
2. What does SYN followed by RST mean?
3. SYN is repeated with no reply. What is likely?

## 8. Ethics and safety note

Capture only your own traffic or a lab you control. Capturing other people's communications is illegal in many places. Files can contain passwords and cookies, so `.gitignore` excludes `*.pcap`.

## 9. Documentation

Save your labelled packet list, not the capture, in `labs/`. Commit with `networking: complete lesson 05 (packet analysis)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `Operation not permitted` | Capturing needs privileges | Use `sudo` for the capture only |
| Nothing captured | Wrong interface | Use `lo` for local traffic; check `tcpdump -D` |
| Filter `syntax error` | Display syntax used in tcpdump | See the filter table |

## Further reading

- `man tcpdump`, `man pcap-filter`, the Wireshark User's Guide

## Answers

1. The display filter.
2. The host answered, but nothing is listening on that port, or a firewall rejected it.
3. A firewall is dropping the packets, or the host is down.
