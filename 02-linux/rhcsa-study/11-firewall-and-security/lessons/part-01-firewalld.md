---
title: firewalld Zones, Services, and Rules
status: draft
level: beginner
time: 60 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/07-networking/lessons/part-01-nmcli-hostnames-and-troubleshooting]
tools: [firewall-cmd, ss, curl]
lab-safe: yes
---

# Part 01: firewalld Zones, Services, and Rules

> After this lesson you can allow only the traffic a server needs, and make the rules survive a reboot.

## 1. Concept

**firewalld** groups rules into **zones**, which are levels of trust. Each interface or source address belongs to one zone. A **service** is a named set of ports, such as `http`.

There are two copies of the rules: **runtime** (active now) and **permanent** (loaded at boot and on reload). Think of a whiteboard and the printed handbook.

## 2. Why it matters

- **Defender's view:** deny by default, allow by need, and review the list regularly.
- **Attacker's view:** forgotten open ports are the first thing found from outside.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `firewall-cmd --state` | Is it running? |
| `firewall-cmd --get-active-zones` | Zones in use |
| `firewall-cmd --list-all` | Rules in the default zone |
| `firewall-cmd --permanent --add-service=http` | Allow a service |
| `firewall-cmd --permanent --add-port=8080/tcp` | Allow a port |
| `firewall-cmd --permanent --remove-service=X` | Remove a rule |
| `firewall-cmd --permanent --zone=Z --add-source=CIDR` | Bind addresses to a zone |
| `firewall-cmd --reload` | Load the permanent rules |
| `firewall-cmd --runtime-to-permanent` | Save what is active |

Parrot and Debian users often see `ufw` instead. The ideas are the same, but the exam uses firewalld.

## 4. Demonstration

```bash
sudo dnf install -y httpd
sudo systemctl enable --now firewalld httpd
echo 'lab page' | sudo tee /var/www/html/index.html
curl -s http://localhost                        # works on the VM itself
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --reload
sudo firewall-cmd --list-services
```

Before the rule, `curl --max-time 5 http://VM_ADDRESS` from the Parrot host fails. Afterwards it returns `lab page`.

Allow SSH from one network only, using the VM console:

```bash
sudo firewall-cmd --permanent --new-zone=admin
sudo firewall-cmd --permanent --zone=admin --add-source=192.168.122.0/24
sudo firewall-cmd --permanent --zone=admin --add-service=ssh
sudo firewall-cmd --permanent --zone=public --remove-service=ssh
sudo firewall-cmd --reload
```

Traffic from that network now uses the `admin` zone **instead of** `public`, so it no longer gets `public`'s `http` rule. Add `http` to `admin` as well if you need it.

## 5. Hands-on practice

1. Complete the web server demonstration, testing from the host before and after.
2. Add port 8080/tcp at runtime only, reload, and see it disappear.
3. Build the `admin` zone and confirm SSH still works from the host.
4. Reboot and compare `--list-all` with your notes.

## 6. Verification

- [ ] The page loads from the host after a reboot.
- [ ] `firewall-cmd --list-all` and `--permanent --list-all` agree.

## 7. Check yourself

1. You added a permanent rule, but nothing changed. Why?
2. The port is allowed, but the connection is refused. What next?
3. Why prefer `--add-service` to `--add-port`?

## 8. Ethics and safety note

Keep console access when changing SSH rules. Do not switch a firewall off to make something work; find the missing rule.

## 9. Documentation

Commit with `rhcsa: complete module 11 (firewalld)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Rule lost after reboot | Runtime only | Repeat with `--permanent` |
| Rule present but ignored | Interface or source is in another zone | `--get-active-zones` |
| `No route to host` | Firewall rejected it | Add the rule in the right zone |

## Further reading

- `man firewall-cmd`, `man firewalld.zones`

## Answers

1. Permanent rules need `--reload`.
2. Check that a service is listening on the right address with `ss -tlnp`.
3. It is readable and covers all the ports the service needs.
