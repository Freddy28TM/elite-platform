---
title: Network Configuration with nmcli, Hostnames, and Troubleshooting
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [03-networking/02-addressing-and-subnetting, 02-linux/rhcsa-study/06-software-management/lessons/part-01-dnf-repositories-and-flatpak]
tools: [nmcli, ip, ss, hostnamectl, getent, ping]
lab-safe: yes
---

# Part 01: Network Configuration, Hostnames, and Troubleshooting

> After this lesson you can set persistent IPv4 and IPv6 addresses, configure name resolution, and diagnose a broken connection in order.

## 1. Concept

**NetworkManager** owns the network settings. A **device** is the hardware (`enp1s0`); a **connection** is a saved profile applied to it, like a saved address card. `ip` shows or changes the live state and is lost on reboot; `nmcli` saves.

Profiles are stored in `/etc/NetworkManager/system-connections/`. Name lookups follow `/etc/nsswitch.conf`, normally `/etc/hosts` first, then DNS.

## 2. Why it matters

- **Defender's view:** knowing the expected addresses, routes, and listening ports makes the unexpected stand out.
- **Attacker's view:** changed DNS or hosts entries redirect users silently.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `nmcli device status` | Devices and their connections |
| `nmcli con show NAME` | One profile in detail |
| `nmcli con mod NAME KEY VALUE` | Change a saved profile |
| `nmcli con up NAME` | Apply it |
| `nmtui` | Text menus for the same job |
| `ip -br a` / `ip route` / `ip -6 route` | Addresses and routes |
| `ss -tulnp` | Listening ports and their programs |
| `hostnamectl set-hostname NAME` | Set the persistent hostname |
| `getent hosts NAME` | Resolve the way applications do |
| `ping -c 3 HOST` | Test reachability |

## 4. Demonstration

Replace `enp1s0` with the connection name from `nmcli con show`, and use addresses that match your libvirt network. Work from the console, because a mistake cuts SSH.

```bash
sudo nmcli con mod enp1s0 \
  ipv4.method manual ipv4.addresses 192.168.122.50/24 \
  ipv4.gateway 192.168.122.1 ipv4.dns 192.168.122.1 \
  ipv6.method manual ipv6.addresses fd00:122::50/64 \
  connection.autoconnect yes
sudo nmcli con up enp1s0
ip -br a
sudo hostnamectl set-hostname rhcsa-lab.localdomain
echo '192.168.122.50 rhcsa-lab.localdomain rhcsa-lab' | sudo tee -a /etc/hosts
getent hosts rhcsa-lab
```

### Troubleshooting order

1. **Link:** `ip -br link` shows `UP`.
2. **Address:** `ip -br a` shows the right address and prefix.
3. **Gateway:** `ip route`, then ping the gateway.
4. **Beyond:** ping an outside address.
5. **Names:** `getent hosts rockylinux.org`.
6. **Service:** `ss -tulnp` on the server, then the firewall (module 11).

Stop at the first failure and fix that.

## 5. Hands-on practice

1. Record your current settings, then set a static address as above.
2. Add a second IPv4 address: `nmcli con mod NAME +ipv4.addresses ADDR/24`.
3. Reboot and confirm both remain.
4. Set a wrong DNS server, use the list to find the fault, and repair it.
5. Return to DHCP: set `ipv4.method auto` and clear `ipv4.addresses`, `ipv4.gateway`, and `ipv4.dns` with `""`.

## 6. Verification

- [ ] Addresses survive a reboot.
- [ ] `getent hosts rhcsa-lab` returns the right address.
- [ ] I found the DNS fault by following the order.

## 7. Check yourself

1. Why does an address set with `ip addr add` vanish after a reboot?
2. Pinging an address works but a name fails. Where is the fault?
3. What does the `+` in `+ipv4.addresses` do?

## 8. Ethics and safety note

Use only addresses inside your lab network. A duplicate address on a shared network disrupts other people.

## 9. Documentation

Commit with `rhcsa: complete module 07 (networking)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Changes have no effect | Profile not re-applied | `nmcli con up NAME` |
| `/etc/resolv.conf` edits disappear | NetworkManager manages it | Set `ipv4.dns` in the profile |
| DHCP address returns | Method is still `auto` | Set `ipv4.method manual` |

## Further reading

- `man nmcli-examples`, `man nm-settings-nmcli`

## Answers

1. It changes only the running kernel, not the saved profile.
2. Name resolution: the DNS setting, the DNS server, or `/etc/hosts`.
3. It appends instead of replacing.
