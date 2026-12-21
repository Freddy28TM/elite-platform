---
title: Network Detection with Suricata and Zeek
status: draft
level: intermediate
time: 90 min
created: 2026-12-19
prerequisites: [03-networking/05-packet-analysis, 07-blue-team/01-logging-fundamentals]
tools: [suricata, zeek, jq]
lab-safe: yes
---

# Network Detection with Suricata and Zeek

> After this lesson you can run a rule against a capture, read the alert, and reduce false alarms.

## 1. Concept

**Suricata** compares traffic with rules and raises alerts, like a guard with a list of descriptions. **Zeek** records a structured diary of every connection without judging it. Use Suricata to notice, and Zeek to investigate.

| Result | Meaning |
|--------|---------|
| True positive | Alert, and it was real |
| False positive | Alert, but harmless |
| False negative | Real, but no alert |

## 2. Why it matters

- **Defender's view:** the network is a second witness when a host's own logs are missing.
- **Attacker's view:** encryption hides contents, but not the addresses, timing, and volume.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `suricata -T -S FILE.rules -l DIR` | Test rules |
| `suricata -r FILE.pcap -S FILE.rules -l DIR` | Run only these rules on a capture |
| `jq 'select(.event_type=="alert")' eve.json` | Show alerts |
| `zeek -C -r FILE.pcap` | Create Zeek logs in this directory |
| `zeek-cut id.orig_h id.resp_h service < conn.log` | Choose columns |

Anatomy of a rule: `action protocol source port -> destination port (options)`. `msg` names it, `content` is what to match, `sid` is its unique number, and `rev` is its version.

## 4. Demonstration

Make a harmless capture of your own server, as in networking lesson 05, requesting `/` and then `/.env`:

```bash
cd ~/bluelab && mkdir -p www out && echo ok > www/index.html
python3 -m http.server 8000 --bind 127.0.0.1 --directory www &
SERVER=$!
sudo timeout 6 tcpdump -i lo -nn -w - 'tcp port 8000' > lab.pcap &
sleep 2
curl -s -o /dev/null http://127.0.0.1:8000/
curl -s -o /dev/null http://127.0.0.1:8000/.env
sleep 5; kill "$SERVER"
```

Run the rules:

```bash
RULES=~/cybersecurity/elite-platform/07-blue-team/rules/suricata/lab.rules
suricata -T -S "$RULES" -l out
suricata -k none -r lab.pcap -S "$RULES" -l out --set vars.address-groups.HOME_NET='[127.0.0.0/8]'
jq -c 'select(.event_type=="alert") | [.alert.signature, .src_ip, .http.url]' out/eve.json
```

Expect one alert, for `/.env`. `-k none` ignores checksums, which are often wrong in loopback captures.

### Tuning

For every alert, ask: is the rule right, is the traffic expected, and what would I do about it? Prefer narrowing a rule to switching it off, and record the reason.

## 5. Hands-on practice

1. Complete the demonstration and get exactly one alert.
2. Request `/notes.env`. Decide whether the rule should match, and adjust it if needed.
3. Lower the count in rule 1000002 and trigger it with a loop of `curl` against your own server.
4. Run Zeek on the same capture and find both requests in `http.log`.

## 6. Verification

- [ ] `suricata -T` succeeds.
- [ ] `/` gives no alert and `/.env` gives one.

## 7. Check yourself

1. Why test a rule with harmless traffic too?
2. What can Zeek still tell you about HTTPS?
3. When should `rev` increase?

## 8. Ethics and safety note

Monitor only networks you run or are authorised to monitor, and tell users where the law or policy requires it.

## 9. Documentation

Commit rules, not captures: `blueteam: complete lesson 02 (network detection)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| No alerts at all | `HOME_NET` or checksums | Use the `--set` and `-k none` options above |
| Rule fails to load | Missing `;` or a duplicate `sid` | Read the `-T` output |

## Further reading

- The Suricata and Zeek documentation (docs.suricata.io, docs.zeek.org)

## Answers

1. To find false positives before the rule goes live.
2. Addresses, times, volumes, and often the server name and certificate details.
3. Whenever the rule changes.
