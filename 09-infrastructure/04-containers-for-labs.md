---
title: Containers for Labs
status: draft
level: intermediate
time: 60 min
created: 2026-12-19
prerequisites: [09-infrastructure/01-juice-shop-lab, 02-linux/rhcsa-study/15-containers/lessons/part-01-rootless-podman]
tools: [podman]
lab-safe: yes
---

# Containers for Labs

> After this lesson you can run several practice services together, keep them private, limit their resources, and remove them cleanly.

## 1. Concept

Containers on a shared **podman network** find each other by name. An **internal** network has no route outside, like an office intercom without an outside line.

| Use a container | Use a VM |
|-----------------|----------|
| Web applications, databases | Kernel, boot, or storage practice |
| Quick, disposable services | Malware or untrusted systems |

## 2. Why it matters

- **Defender's view:** disposable, limited environments are easy to reset and reason about.
- **Attacker's view:** containers share the host's kernel, so treat the boundary as thinner than a VM's.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `podman network create --internal NAME` | Private network |
| `podman run --network NAME` | Join it |
| `--memory 512m --cpus 1 --pids-limit 200` | Limit resources |
| `--cap-drop all --security-opt no-new-privileges` | Remove privileges |
| `podman stats --no-stream` | Resource use |
| `podman image inspect IMAGE --format '{{.Digest}}'` | Exact image version |
| `podman system df` | Disk use |

## 4. Demonstration

```bash
podman network create --internal labnet
podman run -d --rm --name web --network labnet --memory 128m --pids-limit 100 \
  docker.io/library/nginx:alpine
podman run --rm --network labnet docker.io/library/alpine wget -qO- http://web | head -4
podman run --rm --network labnet docker.io/library/alpine wget -T 5 -qO- http://example.com   # must fail
podman port web              # prints nothing: not published to the host
podman stop web && podman network rm labnet
```

To use a service from your browser, publish it on `127.0.0.1` only, as in the Juice Shop lab.

## 5. Hands-on practice

1. Complete the demonstration and explain why the fourth command fails.
2. Start Juice Shop with memory and process limits, and watch `podman stats`.
3. Record the digest of each image so that you can repeat the lab exactly.
4. Write `lab-up.sh` and `lab-down.sh`, both safe to run twice.

## 6. Verification

- [ ] `ss -tln` shows no lab port on `0.0.0.0`.
- [ ] After cleanup, `podman ps -a` and `podman network ls` show nothing left over.

## 7. Check yourself

1. What does `--internal` do?
2. Why record a digest instead of only a tag?

## 8. Ethics and safety note

Run only images you trust, rootless, and never with `--privileged`. Do not analyse malware in a container.

## 9. Documentation

Commit with `infra: complete lesson 04 (containers for labs)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Container names do not resolve | Using the default network | Create a named network |
| Container stops suddenly | Memory limit reached | Check `podman inspect`, then raise the limit |

## Further reading

- `man podman-network-create`, `man podman-run`

## Answers

1. It creates a network with no route outside.
2. A tag can be moved to a different image; a digest cannot.
