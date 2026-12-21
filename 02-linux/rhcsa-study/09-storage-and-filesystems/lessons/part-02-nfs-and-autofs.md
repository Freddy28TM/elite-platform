---
title: NFS Mounts and autofs
status: draft
level: intermediate
time: 60 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/09-storage-and-filesystems/lessons/part-01-partitions-filesystems-and-fstab]
tools: [mount.nfs, showmount, exportfs, automount]
lab-safe: yes
---

# Part 02: NFS Mounts and autofs

> After this lesson you can mount a network share by hand, at boot, and on demand.

## 1. Concept

**NFS** lets a machine use a directory stored on another one. **autofs** mounts it only when someone opens it and unmounts it when idle, like a light with a motion sensor.

autofs uses a **master map** (which directory to watch, and which map applies) and a **map** (what to mount under it).

## 2. Why it matters

- **Defender's view:** limit exports to named clients, keep `root_squash` on, and prefer read-only.
- **Attacker's view:** an export open to everyone can expose home directories.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `dnf install nfs-utils autofs` | Install the tools |
| `exportfs -rav` | Re-read `/etc/exports` (server) |
| `showmount -e HOST` | List exports, if the server allows it |
| `mount -t nfs HOST:/PATH DIR` | Mount by hand |
| `systemctl enable --now autofs` | Start on-demand mounting |
| `systemctl reload autofs` | Re-read the maps |

## 4. Demonstration

One VM can act as both server and client.

```bash
sudo dnf install -y nfs-utils autofs
sudo mkdir -p /srv/share/{docs,tools}
echo hello | sudo tee /srv/share/docs/readme.txt
echo '/srv/share 127.0.0.1(rw,sync,root_squash)' | sudo tee /etc/exports.d/lab.exports
sudo systemctl enable --now nfs-server
sudo exportfs -rav
sudo mkdir -p /mnt/nfs
sudo mount -t nfs 127.0.0.1:/srv/share /mnt/nfs
cat /mnt/nfs/docs/readme.txt
sudo umount /mnt/nfs
```

For a mount at boot, the fstab line is:

```text
127.0.0.1:/srv/share  /mnt/nfs  nfs  defaults,_netdev  0 0
```

For autofs with an indirect wildcard map:

```bash
echo '/shares /etc/auto.shares' | sudo tee /etc/auto.master.d/shares.autofs
echo '* -rw,sync 127.0.0.1:/srv/share/&' | sudo tee /etc/auto.shares
sudo systemctl enable --now autofs
ls /shares/docs
findmnt -t nfs4
```

`*` matches whatever name you open and `&` repeats it, so `/shares/docs` mounts `/srv/share/docs`.

## 5. Hands-on practice

1. Complete the manual mount, then the autofs mount.
2. Run `ls /shares` before and after `ls /shares/tools`. Explain the difference.
3. Add a direct map: master line `/- /etc/auto.direct`, map line `/mnt/docs-nfs -ro 127.0.0.1:/srv/share/docs`.
4. Reboot and open `/shares/docs` again.

## 6. Verification

- [ ] `/shares/docs/readme.txt` is readable after a reboot without a manual mount.
- [ ] The direct map works and refuses writes.

## 7. Check yourself

1. Why does `ls /shares` look empty at first?
2. What does `_netdev` do?
3. What does `root_squash` do?

## 8. Ethics and safety note

Export only to lab addresses. Do not mount shares you have not been authorised to use.

## 9. Documentation

Commit with `rhcsa: complete module 09 part 02 (nfs and autofs)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Mount hangs from another host | Firewall | Allow the `nfs` service (module 11) |
| `access denied by server` | Client not in the export | Correct the export, then `exportfs -rav` |
| autofs directory does nothing | Map typo, or not reloaded | `journalctl -u autofs`, then reload |

## Further reading

- `man 5 exports`, `man 5 nfs`, `man 5 autofs`

## Answers

1. Wildcard entries appear only after they are opened.
2. It marks the mount as needing the network, so boot orders it correctly.
3. It maps the client's root user to an unprivileged one on the server.
