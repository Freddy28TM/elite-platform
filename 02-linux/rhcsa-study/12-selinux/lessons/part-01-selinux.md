---
title: SELinux Modes, Contexts, Ports, and Booleans
status: draft
level: intermediate
time: 90 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/11-firewall-and-security/lessons/part-01-firewalld]
tools: [getenforce, semanage, restorecon, setsebool, ausearch]
lab-safe: yes
---

# Part 01: SELinux Modes, Contexts, Ports, and Booleans

> After this lesson you can diagnose an SELinux denial and fix its cause without turning protection off.

## 1. Concept

Ordinary permissions let owners decide. **SELinux** adds rules that the system enforces on everyone, including root's services. Each process and file has a label (**context**): `user:role:type:level`. The **type** matters most. A web server of type `httpd_t` may read files of type `httpd_sys_content_t`, and little else.

It is like a hospital badge: being staff is not enough, the badge must match the ward.

| Mode | Effect |
|------|--------|
| Enforcing | Blocks and logs |
| Permissive | Logs only |
| Disabled | Off; avoid |

## 2. Why it matters

- **Defender's view:** if a service is compromised, SELinux limits what it can reach.
- **Attacker's view:** administrators who disable it remove that barrier.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `getenforce` / `setenforce 0\|1` | Show / change the mode until reboot |
| `ls -Z` / `ps -eZ` | File / process contexts |
| `semanage fcontext -a -t TYPE 'REGEX'` | Record the correct label for a path |
| `restorecon -Rv PATH` | Apply the recorded labels |
| `semanage port -l` | Port labels |
| `semanage port -a -t TYPE -p tcp PORT` | Label a port |
| `getsebool -a` / `setsebool -P NAME on` | List / set booleans (`-P` persists) |
| `ausearch -m AVC -ts recent` | Recent denials |
| `semanage fcontext -l -C` | Your local label changes |

The persistent mode is set by `SELINUX=` in `/etc/selinux/config`. `chcon` changes a label only until the next relabel, so use `semanage fcontext` with `restorecon`.

## 4. Demonstration

```bash
sudo dnf install -y httpd policycoreutils-python-utils
sudo mkdir -p /web
echo 'custom root' | sudo tee /web/index.html
sudo tee /etc/httpd/conf.d/lab.conf >/dev/null <<'CONF'
Listen 8404
<VirtualHost *:8404>
  DocumentRoot /web
</VirtualHost>
<Directory /web>
  Require all granted
</Directory>
CONF
sudo systemctl restart httpd                 # fails: the port has the wrong label
sudo ausearch -m AVC -ts recent | tail -5
```

Fix the port, then the files:

```bash
sudo semanage port -a -t http_port_t -p tcp 8404
sudo systemctl restart httpd
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8404   # 403
ls -dZ /web                                   # default_t
sudo semanage fcontext -a -t httpd_sys_content_t '/web(/.*)?'
sudo restorecon -Rv /web
curl -s http://localhost:8404                 # custom root
```

In a denial, read `scontext` (who), `tcontext` (what), `tclass` (kind of object), and the braces (the action).

## 5. Hands-on practice

1. Work through the demonstration, reading each denial before fixing it.
2. Create a file in `/root`, `mv` it into `/var/www/html`, and compare its label with one you `cp`. Repair it.
3. Check `httpd_can_network_connect`, turn it on persistently, then turn it off.
4. Switch to permissive and back, and confirm the config file says `enforcing`.

## 6. Verification

- [ ] The page works on port 8404 with `getenforce` showing `Enforcing`.
- [ ] `semanage fcontext -l -C` lists my `/web` rule.
- [ ] Everything still works after a reboot.

## 7. Check yourself

1. Why does `mv` cause label problems more often than `cp`?
2. What does `semanage fcontext` do without `restorecon`?
3. How can permissive mode help a diagnosis?
4. Why not accept every rule `audit2allow` suggests?

## 8. Ethics and safety note

Do not disable SELinux to fix an application. Use permissive mode briefly, in the lab, and switch back.

## 9. Documentation

Commit with `rhcsa: complete module 12 (selinux)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `semanage: command not found` | Package missing | Install `policycoreutils-python-utils` |
| `Port already defined` | It has another label | Use `semanage port -m` |
| Denied, but no AVC | Hidden by a dontaudit rule, or not SELinux | Check ordinary permissions; `semodule -DB` shows hidden denials, `semodule -B` restores |

## Further reading

- `man semanage-fcontext`, `man semanage-port`, `man httpd_selinux`

## Answers

1. `mv` keeps the original label; `cp` normally takes the destination's.
2. It records the rule but does not change existing files.
3. If the fault disappears in permissive mode, SELinux policy is involved.
4. It may allow far more than is needed, hiding a labelling error or a real attack.
