---
title: Isolated Lab Network with libvirt
status: draft
level: intermediate
time: 60 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/00-orientation/lab-zero-rhel-vm, 03-networking/02-addressing-and-subnetting]
tools: [virsh, ip, ping]
lab-safe: yes
---

# Isolated Lab Network with libvirt

> After this lesson you have a network where vulnerable machines can reach each other and your host, but not your home network or the internet.

## 1. Concept

| Type | Guests can reach | Use for |
|------|------------------|---------|
| NAT (`default`) | Internet, host | Updating trusted VMs |
| Host-only (no forwarding) | Host, each other | Vulnerable targets |
| Bridged | Your real LAN | Avoid in this course |

A host-only network is a room with no outside door.

## 2. Why it matters

- **Defender's view:** isolation contains mistakes.
- **Attacker's view:** an exposed practice machine is an easy way into your home network.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `virsh net-define FILE` | Save a network |
| `virsh net-start NAME` / `net-autostart NAME` | Start / start at boot |
| `virsh net-dumpxml NAME` | Show its settings |
| `virsh domiflist VM` | A VM's network connections |
| `virsh net-dhcp-leases NAME` | Addresses given out |

## 4. Demonstration

`lab-isolated.xml`:

```xml
<network>
  <name>lab-isolated</name>
  <bridge name="virbr-lab" stp="on" delay="0"/>
  <ip address="10.10.10.1" netmask="255.255.255.0">
    <dhcp><range start="10.10.10.100" end="10.10.10.200"/></dhcp>
  </ip>
</network>
```

There is no `<forward>` element, and that is what makes it isolated.

```bash
export LIBVIRT_DEFAULT_URI=qemu:///system
virsh net-define lab-isolated.xml
virsh net-start lab-isolated
virsh net-dumpxml lab-isolated | grep -c '<forward'     # must print 0
virsh domiflist metasploitable2                         # note the current network
```

With the VM shut down, change its connection with `virsh edit metasploitable2`, setting `<source network='lab-isolated'/>`. Check that it has **only one** interface.

Guests can still reach services listening on your host, so close or filter those you do not need.

## 5. Hands-on practice

1. Create the network and move one VM to it.
2. From the VM, ping `10.10.10.1` (works) and `1.1.1.1` (must fail).
3. Check the host with `ss -tlnp` and note what the VM could reach.

## 6. Verification

- [ ] The vulnerable VM has one interface, on `lab-isolated`.
- [ ] It cannot reach the internet or my LAN.

## 7. Check yourself

1. Which XML element would give internet access?
2. Why check for a second interface?

## 8. Ethics and safety note

Never bridge a vulnerable machine to a shared network, even briefly. Update trusted VMs on NAT, then move them back.

## 9. Documentation

Commit with `infra: complete lesson 02 (isolated network)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Network will not start | Address range already in use | Choose another private range |
| VM has no address | Old static settings | Use DHCP, or set an address in the range |

## Further reading

- libvirt.org/formatnetwork.html

## Answers

1. `<forward>`.
2. One extra connection can bypass the isolation.
