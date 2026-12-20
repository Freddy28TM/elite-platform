---
title: SSH Tunneling and proxychains
status: draft
level: intermediate
time: 75 min
created: 2026-12-20
prerequisites: [08-pivoting/01-pivoting-concepts]
tools: [ssh, proxychains, sshuttle, nmap]
lab-safe: yes
---

# Lesson 08.02 — SSH Tunneling and proxychains

> After this lesson you can build local, remote, and dynamic (SOCKS) SSH tunnels, drive tools through proxychains, and use sshuttle as a "VPN over SSH."

## 1. Concept

SSH can forward ports, so if you have SSH access to (or from) the pivot, you get tunneling for free:

- **Local forward (`-L`):** bring a *remote* service to a local port on your box.
- **Remote forward (`-R`):** push a *local* service to a port on the remote side (useful when the pivot can reach you but not vice-versa).
- **Dynamic forward (`-D`):** a local **SOCKS proxy** that routes anything through the pivot. Pair with **proxychains**.
- **sshuttle:** turns an SSH session into a lightweight VPN to the hidden subnet — no proxychains needed.

Analogy: `-L` pulls one faucet to your sink; `-R` runs a hose back to their place; `-D` plumbs your whole house through theirs; sshuttle quietly reroutes your water main.

New terms (→ `GLOSSARY.md`): **-L/-R/-D**, **SOCKS**, **proxychains**, **sshuttle**.

## 2. Why it matters

- **Defender's view:** SSH tunnels blend into normal admin traffic — detection relies on noticing a host forwarding unexpected ports or a workstation SSHing to servers.
- **Attacker's view:** no extra tools to upload if SSH exists; `-D` + proxychains or sshuttle unlocks the whole hidden subnet fast.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `ssh -L 3389:10.10.20.6:3389 user@pivot` | Local forward: pivot's view of :3389 → your `localhost:3389` |
| `ssh -R 9001:127.0.0.1:9001 user@pivot` | Remote forward: your :9001 reachable from pivot |
| `ssh -D 1080 user@pivot` | Dynamic SOCKS proxy on `localhost:1080` |
| `ssh -fN -D 1080 user@pivot` | Same, backgrounded, no shell |
| `proxychains nmap -sT -Pn 10.10.20.6` | Run a tool through the SOCKS proxy |
| `sshuttle -r user@pivot 10.10.20.0/24` | VPN-like route of a subnet over SSH |

Set proxychains to the SOCKS port: in `/etc/proxychains4.conf` → `socks5 127.0.0.1 1080`.

## 4. Demonstration

**Dynamic SOCKS + proxychains (the workhorse):**

```bash
ssh -fN -D 1080 bob@192.168.56.11          # SOCKS proxy to the hidden net via WS01
# ensure proxychains4.conf ends with: socks5 127.0.0.1 1080
proxychains -q nmap -sT -Pn -p 22,80,445,3389 10.10.20.6
```

```text
[proxychains] Strict chain ... 127.0.0.1:1080 ... 10.10.20.6:445 ... OK
445/tcp open  microsoft-ds
```

Note `nmap -sT` (TCP connect) — SOCKS can't carry raw SYN/UDP scans, so use connect scans and `-Pn`.

**Local forward to one service:**

```bash
ssh -L 3389:10.10.20.6:3389 bob@192.168.56.11
xfreerdp /v:127.0.0.1 /u:admin        # RDP to the internal host via your localhost
```

**sshuttle (cleanest, if you have SSH + python on pivot):**

```bash
sshuttle -r bob@192.168.56.11 10.10.20.0/24
nmap -sT 10.10.20.6                     # now works directly, no proxychains
```

What to notice: `-D` + proxychains is universal but limited to TCP-connect; sshuttle feels like a real route and needs no per-tool proxying. Use `-R` when the *pivot* must reach *you* (e.g. a reverse shell from the hidden subnet).

## 5. Hands-on practice

Target: *your lab with an SSH-capable pivot.*

1. Start a dynamic SOCKS proxy (`ssh -fN -D 1080`), set proxychains.
2. `proxychains nmap -sT -Pn` a host in the hidden subnet.
3. Local-forward one service and connect to it via `localhost`.
4. Repeat the subnet access with `sshuttle` and compare ergonomics.
5. Demonstrate a remote forward (`-R`) to catch a shell from the hidden net.

## 6. Verification

- [ ] I scanned a hidden host through a SOCKS proxy.
- [ ] I reached one internal service via a local forward.
- [ ] I used sshuttle to route a whole subnet.
- [ ] I understand when to use `-R`.

## 7. Check yourself

1. What does `-L` vs `-R` vs `-D` do?
2. Why must you use `-sT -Pn` with proxychains?
3. When is a remote forward (`-R`) the right choice?
4. What advantage does sshuttle have over proxychains?

(Answers at the bottom.)

## 8. Ethics and safety note

Tunnels cross segmentation on purpose — lab/authorized scope only. Backgrounded tunnels (`-fN`) are easy to forget; tear them down when done (`ps`, `kill`). See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Save the tunnel commands, proxychains config, and what you reached to `12-labs/<box>/`. Commit:

```bash
git add -A && git commit -m "redteam: add pivoting 08.02 (ssh tunneling and proxychains)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| proxychains "denied" | Wrong SOCKS port | Match conf `socks5 127.0.0.1 1080` to your `-D` port |
| nmap via proxy wrong/slow | Using SYN/UDP | Use `-sT -Pn`; scan fewer ports |
| `-L` connects to nothing | Wrong target:port | Verify the internal host/port from the pivot first |
| sshuttle fails | No python on pivot | Fall back to `-D` + proxychains |

## Further reading

- OpenSSH tunneling man page; sshuttle docs; HackTricks "SSH tunneling".

## Answers

1. `-L` forwards a remote service to your local port; `-R` exposes your local port on the remote side; `-D` creates a local SOCKS proxy routing through the pivot.
2. SOCKS proxies only relay full TCP connections, so you need a connect scan (`-sT`) and must skip host discovery (`-Pn`).
3. When the pivot (or a host behind it) can reach you but you can't reach it — e.g. catching a reverse shell from the hidden subnet.
4. It routes the whole subnet transparently (like a VPN), so tools work directly without per-command proxying.
