---
title: Firewalls and Network Segmentation
status: draft
level: intermediate
time: 75 min
created: 2026-12-19
prerequisites: [03-networking/05-packet-analysis]
tools: [nft, virsh, firewall-cmd]
lab-safe: yes
---

# Firewalls and Network Segmentation

> After this lesson you can divide a small network into zones, write down what may cross between them, and test that the rules hold.

## 1. Concept

**Segmentation** divides a network so one problem does not become everyone's, like watertight doors in a ship. A **firewall** is the door. A **stateful** firewall remembers connections, so replies to allowed traffic return automatically.

Start with **default deny**: block everything, then allow what has a reason.

## 2. Why it matters

- **Defender's view:** segmentation limits how far an intruder gets and gives you places to watch.
- **Attacker's view:** a flat network lets one weak machine reach all the others.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `nft list ruleset` | Show active rules |
| `nft -c -f FILE` | Check a file without loading it |
| `nft -f FILE` | Load a file |
| `virsh net-list --all` | Lab networks |
| `firewall-cmd --get-active-zones` | Zones on RHEL systems |

## 4. Demonstration

### Design first

| Zone | Contains | Trust |
|------|----------|-------|
| Admin | Your workstation | High |
| Servers | Web, database | Medium |
| Targets | Deliberately vulnerable VMs | None |

| From | To | Allow | Reason |
|------|----|-------|--------|
| Admin | Servers | 22, 443/tcp | Management and use |
| Admin | Targets | Any | Lab exercises |
| Servers | Targets | None | No need |
| Targets | Any | None | They must not reach out |

Every allowed row needs a reason. Anything missing from the table is denied.

### Then the rules

`host-policy.nft`, for a server:

```text
table inet labfilter {
  chain input {
    type filter hook input priority 0; policy drop;
    ct state established,related accept
    ct state invalid drop
    iif "lo" accept
    meta l4proto { icmp, ipv6-icmp } accept
    ip saddr 192.168.122.0/24 tcp dport 22 accept
    tcp dport 443 accept
    limit rate 5/minute log prefix "lab-drop: "
  }
}
```

Use it on a VM where firewalld is not managing rules, with the console open:

```bash
sudo nft -c -f host-policy.nft && sudo nft -f host-policy.nft
sudo nft list table inet labfilter
sudo journalctl -k | grep lab-drop
sudo nft delete table inet labfilter      # undo
```

## 5. Hands-on practice

1. Draw the zones of your own lab and fill in the table.
2. Load the policy on a VM. Test one allowed and one denied port from the host.
3. Find the denied attempt in the log.
4. Remove the `established,related` line, predict the effect, then test and restore it.

## 6. Verification

- [ ] Every rule matches a row in my table.
- [ ] I tested denied traffic, not only allowed traffic.

## 7. Check yourself

1. Why does `established,related` come first?
2. What is the difference between drop and reject?
3. Is a VLAN without filtering between VLANs segmentation?

## 8. Ethics and safety note

Change only firewalls you run. Keep console access, so a mistake does not lock you out.

## 9. Documentation

Save the design in `labs/`. Commit with `networking: complete lesson 07 (segmentation)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| SSH stops after loading | No rule for your address | Delete the table from the console |
| Outbound connections hang | No `established,related` rule | Restore it |
| Rules vanish on reboot | Loaded by hand only | Save in the distribution's nftables configuration |

## Further reading

- `man nft`, NIST SP 800-41 (firewall policy)

## Answers

1. Most packets belong to existing connections, and replies need it.
2. Drop is silent; reject sends an error so the client fails quickly.
3. Not by itself. Without rules at the router, traffic still passes between them.
