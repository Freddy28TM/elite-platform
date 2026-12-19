---
title: Partitions, Filesystems, and fstab
status: draft
level: intermediate
time: 90 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/08-ssh-and-remote-administration/lessons/part-01-ssh-keys-transfer-and-hardening]
tools: [lsblk, parted, mkfs, blkid, mount, findmnt]
lab-safe: yes
---

# Part 01: Partitions, Filesystems, and fstab

> After this lesson you can partition a spare disk, format it as XFS, ext4, or VFAT, and mount it so it survives a reboot.

## 1. Concept

A disk is a plot of land, **partitions** are the fences, a **filesystem** is the building, and a **mount point** is the door. **GPT** is the modern partition table.

`/etc/fstab` lists what to mount at boot. Use a **UUID** or label there, because names like `/dev/vdb` can change.

## 2. Why it matters

- **Defender's view:** separate filesystems stop logs filling the root disk, and options such as `nodev`, `nosuid`, and `noexec` limit abuse.
- **Attacker's view:** deleted data can stay on a disk until it is overwritten.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `lsblk -f` | Disks, filesystems, UUIDs, mounts |
| `parted -s DISK mklabel gpt` | New partition table (**erases the disk**) |
| `parted -s DISK mkpart NAME START END` | Create a partition |
| `parted -s DISK rm N` | Delete partition N |
| `udevadm settle` | Wait for the new device names |
| `mkfs.xfs` / `mkfs.ext4` / `mkfs.vfat` | Create a filesystem |
| `blkid DEV` | Show UUID and type |
| `xfs_admin -L` / `e2label` | Set a label |
| `mount -a` | Mount everything in fstab |
| `findmnt --verify` | Check fstab for mistakes |
| `df -hT` / `du -sh DIR` | Free space / directory size |

## 4. Demonstration

Add two 2 GB practice disks from the Parrot host, with the VM shut down:

```bash
for d in vdb vdc; do
  qemu-img create -f qcow2 /data/vm-images/libvirt/rhcsa-lab-$d.qcow2 2G
  virsh attach-disk rhcsa-lab /data/vm-images/libvirt/rhcsa-lab-$d.qcow2 $d \
    --driver qemu --subdriver qcow2 --config
done
```

On the VM, **first confirm that the disk is empty and is the one you mean**:

```bash
lsblk -f
sudo parted -s /dev/vdb mklabel gpt
sudo parted -s /dev/vdb mkpart data xfs 1MiB 801MiB
sudo parted -s /dev/vdb mkpart docs ext4 801MiB 1201MiB
sudo udevadm settle
sudo mkfs.xfs -L data /dev/vdb1
sudo mkfs.ext4 -L docs /dev/vdb2
sudo mkdir -p /mnt/data /mnt/docs
sudo cp /etc/fstab /etc/fstab.orig
echo "UUID=$(sudo blkid -s UUID -o value /dev/vdb1) /mnt/data xfs defaults 0 0" | sudo tee -a /etc/fstab
echo "LABEL=docs /mnt/docs ext4 defaults,nodev,nosuid 0 2" | sudo tee -a /etc/fstab
sudo findmnt --verify
sudo systemctl daemon-reload
sudo mount -a
df -hT /mnt/data /mnt/docs
```

The fstab fields are: device, mount point, type, options, dump, and fsck order.

## 5. Hands-on practice

1. Take a snapshot, then complete the demonstration.
2. Add a third 200 MiB partition, format it as VFAT, and mount it at `/mnt/fat` by UUID.
3. Reboot and confirm that all three are mounted.
4. Unmount the VFAT partition, remove its fstab line, and delete it.

## 6. Verification

- [ ] `findmnt --verify` reports no errors.
- [ ] All mounts return after a reboot.
- [ ] The existing partitions kept their data when I added the third.

## 7. Check yourself

1. Why use a UUID in fstab?
2. Why run `mount -a` before rebooting?
3. Can XFS be shrunk?

## 8. Ethics and safety note

`mklabel` and `mkfs` destroy data. Run them only on the lab VM, and check `lsblk` every time.

## 9. Documentation

Commit with `rhcsa: complete module 09 part 01 (storage)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Boot stops in emergency mode | Bad fstab line | Log in as root, remount `/` read-write, correct the line |
| `target is busy` on unmount | A process is using it | `fuser -vm DIR`, or leave that directory |
| New partition is missing | Kernel has not re-read the table | `partprobe`, then `udevadm settle` |

## Further reading

- `man 5 fstab`, `man parted`, `man mkfs.xfs`

## Answers

1. It identifies the filesystem itself, whatever name the disk gets.
2. It exposes mistakes while the system is still running.
3. Treat it as no. Back up, recreate smaller, and restore.
