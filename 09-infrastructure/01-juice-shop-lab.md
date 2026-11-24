---
title: Lab - OWASP Juice Shop (Your Legal Practice Target)
status: draft
level: beginner
time: 45 min
created: 2026-11-24
prerequisites: [01-docs/ETHICS-AND-LEGAL.md, 03-networking/04-http-and-tls]
tools: [podman, curl, a web browser]
lab-safe: yes
---

# Lab: OWASP Juice Shop

> After this lesson you have a deliberately vulnerable web shop running on your own machine, reachable only from you, that you can attack as much as you like. Every web technique in this course is practiced here before it goes anywhere near a real program.

## 1. Concept

**OWASP Juice Shop** is an online shop built by security professionals to be full of realistic vulnerabilities (injection, broken access control, XSS, and more). It ships as a container image, so one command starts it and one command throws it away.

A **container** is a lightweight, isolated way to run software. **Podman** runs containers without needing a background service or root access. An **image** is the packaged software; a **container** is a running copy.

Two choices keep it safe:

- `-p 127.0.0.1:3000:3000` publishes the app **only on your own machine**. Without the `127.0.0.1` part, anyone on your Wi-Fi could reach a deliberately vulnerable app.
- `--rm` deletes the container when it stops, so every start is a clean slate.

## 2. Why it matters

- **Defender's view:** a safe copy of real bug classes shows what vulnerable code looks like, and lets you test whether a fix works.
- **Attacker's view:** it is the legal place to make mistakes. Every technique here is something you may later use on a real program, but only inside its scope.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `podman pull IMAGE` | Download an image |
| `podman run -d --rm --name NAME -p 127.0.0.1:HOSTPORT:CONTAINERPORT IMAGE` | Start a container in the background, local only |
| `podman ps` | List running containers |
| `podman logs NAME` | Show a container's output |
| `podman stop NAME` | Stop it (and, with `--rm`, delete it) |
| `podman rmi IMAGE` | Delete the downloaded image |
| `podman system df` | See how much disk containers use |

## 4. Demonstration

**Check disk first.** The image is a few hundred MB and is stored on your system disk. Make sure you have room:

```bash
df -h /
podman system df
```

**Download and start it** (the first pull is slow on a slow connection; be patient):

```bash
podman pull docker.io/bkimminich/juice-shop
podman run -d --rm --name juice-shop -p 127.0.0.1:3000:3000 docker.io/bkimminich/juice-shop
podman ps
```

**Check that it answers, and that it is local only:**

```bash
curl -sI http://127.0.0.1:3000 | head -3
ss -tln | grep 3000
```

In `ss` output you should see `127.0.0.1:3000`, **not** `0.0.0.0:3000` and not your LAN address. If you see `0.0.0.0`, stop the container and re-run with the exact command above.

**Open it** in a browser at `http://127.0.0.1:3000`. You should see the shop front page.

**Stop it when finished:**

```bash
podman stop juice-shop
```

Because of `--rm`, the container and any accounts you created are gone. The next start is fresh.

## 5. Hands-on practice

1. Start Juice Shop with the command above and confirm it is local only.
2. Browse the shop as a normal customer: look at products, search, register an account, log in, add something to the basket.
3. While you browse, write down every kind of input you see (search box, login form, review box, URL parameters).
4. Find the **Score Board**. It is a page that lists all the hacking challenges, and it is hidden. Finding it is the first challenge. Hint: web apps often reveal their pages in the JavaScript they send to your browser (open the browser developer tools, Sources tab).
5. Stop the container. Start it again and confirm your account is gone.

## 6. Verification

- [ ] `podman ps` showed `juice-shop` running.
- [ ] `ss -tln` showed it bound to `127.0.0.1:3000` only.
- [ ] I found the Score Board, or I wrote down what I tried.
- [ ] After a restart, my test account no longer existed.
- [ ] I saved notes in `09-infrastructure/labs/01-juice-shop.md`.

## 7. Check yourself

1. Why do we write `127.0.0.1:3000:3000` instead of `3000:3000`?
2. What does `--rm` do, and why is it useful in a lab?
3. What is the difference between an image and a container?
4. Why is it fine to attack Juice Shop but not a real company's website without permission?
5. Where would a hidden page of a web app often be revealed?

## 8. Ethics and safety note

Juice Shop is safe to attack because **you** own the instance and it is reachable only from your machine. If you ever expose it to a network, other people can attack it and, through it, possibly your machine. Never run it bound to `0.0.0.0` on a shared network.

## 9. Documentation

```bash
mkdir -p 09-infrastructure/labs && nano 09-infrastructure/labs/01-juice-shop.md
git add -A && git commit -m "infra: complete juice shop lab setup"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Pull is very slow or resets | Unstable connection | Re-run `podman pull`; it resumes completed layers |
| `address already in use` on 3000 | Another program uses that port | Use `-p 127.0.0.1:3001:3000` and browse port 3001 |
| `podman: command not found` | Not installed | `sudo apt-get install -y podman` |
| Not enough disk | Image is large | Free space first (`./11-scripts/free-space.sh`), or `podman rmi` it when done |

## Further reading

- OWASP Juice Shop project page and its companion guide, "Pwning OWASP Juice Shop"
- `man podman-run`

## Answers

1. It publishes the port only on the loopback interface, so only your own machine can reach the app. Without it, the port is open to your whole network.
2. It deletes the container when it stops. Every start is a clean, known state, and no stale data or accounts accumulate.
3. An image is the packaged, read-only software; a container is a running instance created from it.
4. Because you own the instance and nobody else can reach it. A real company's site needs the owner's permission, given through a program's written scope.
5. In the JavaScript and route definitions the app sends to your browser, which you can read in the developer tools.
