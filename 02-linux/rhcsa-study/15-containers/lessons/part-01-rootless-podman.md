---
title: Rootless Containers with Podman
status: draft
level: intermediate
time: 75 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/12-selinux/lessons/part-01-selinux]
tools: [podman, systemctl, loginctl]
lab-safe: yes
---

# Part 01: Rootless Containers with Podman

> After this lesson you can run a container as an ordinary user, keep its data, and start it at boot. This module is a bonus: containers were not in the RHEL 10 exam objectives when the objective map was written.

## 1. Concept

An **image** is a recipe with its ingredients packed; a **container** is a meal cooked from it. Containers share the host's kernel, so they are lighter than virtual machines and less isolated. **Rootless** means the container's root user is only an ordinary user on the host.

## 2. Why it matters

- **Defender's view:** rootless operation, pinned images, and few privileges limit damage.
- **Attacker's view:** privileged containers and mounted host directories weaken the boundary.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `podman pull IMAGE` | Download an image |
| `podman run -d --name N -p 8080:80 IMAGE` | Run in the background with a published port |
| `podman ps -a` | List containers |
| `podman logs N` | Show output |
| `podman exec -it N sh` | Open a shell inside |
| `podman stop N` / `rm N` | Stop / delete |
| `podman images` / `rmi` | List / delete images |
| `podman build -t NAME .` | Build from a `Containerfile` |
| `loginctl enable-linger USER` | Let user services run without a login |

## 4. Demonstration

```bash
sudo dnf install -y podman
mkdir -p ~/web && echo 'container page' > ~/web/index.html
podman run -d --name web -p 8080:80 -v ~/web:/usr/share/nginx/html:ro,Z docker.io/library/nginx:alpine
curl -s http://localhost:8080
```

`:Z` gives the directory a private SELinux label for this container. Never use it on a system directory or your whole home directory.

To start at boot, use a **Quadlet** file, `~/.config/containers/systemd/web.container`:

```ini
[Container]
Image=docker.io/library/nginx:alpine
PublishPort=8080:80
Volume=%h/web:/usr/share/nginx/html:ro,Z

[Install]
WantedBy=default.target
```

```bash
podman rm -f web
systemctl --user daemon-reload
systemctl --user start web.service
sudo loginctl enable-linger "$USER"
```

The unit is generated, so you do not run `enable`; the `[Install]` section handles boot.

## 5. Hands-on practice

1. Run the web container and change the page from the host.
2. Delete and recreate the container, and confirm the page remains.
3. Create the Quadlet, reboot, and test before logging in.
4. Build a small image from a `Containerfile` that adds your own page.

## 6. Verification

- [ ] `podman info | grep rootless` shows `true`.
- [ ] The page is served after a reboot.

## 7. Check yourself

1. Where should data that must last be kept?
2. Why can a rootless container not publish port 80 by default?
3. What does lingering do?

## 8. Ethics and safety note

Use images from sources you trust, and avoid `--privileged`. Do not expose lab containers beyond your lab network.

## 9. Documentation

Commit with `rhcsa: complete module 15 (containers)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `Permission denied` on a volume | SELinux label | Add `:Z` |
| Quadlet service not found | Error in the file | `/usr/libexec/podman/quadlet -dryrun -user` |
| Stops at logout | No lingering | `loginctl enable-linger` |

## Further reading

- `man podman-run`, `man podman-systemd.unit`

## Answers

1. In a volume or a mounted host directory.
2. Ports below 1024 are restricted for ordinary users.
3. It keeps the user's service manager running without a login session.
