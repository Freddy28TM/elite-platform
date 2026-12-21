---
title: Logical Volumes and Swap
status: draft
level: intermediate
time: 90 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/09-storage-and-filesystems/lessons/part-01-partitions-filesystems-and-fstab]
tools: [pvcreate, vgcreate, lvcreate, lvextend, mkswap, swapon]
lab-safe: yes
---

# Part 01: Logical Volumes and Swap

> After this lesson you can build LVM storage, grow it while it is in use, and add swap without losing data.

## 1. Concept

LVM puts a flexible layer between disks and filesystems. **Physical volumes** (PVs) are bags of bricks, a **volume group** (VG) is the combined pile, and **logical volumes** (LVs) are walls built from it. A brick is an **extent**, 4 MiB by default.

**Swap** is disk space used when memory runs short.

## 2. Why it matters

- **Defender's view:** room to grow prevents outages, and snapshots help preserve evidence.
- **Attacker's view:** swap can contain secrets that were once in memory, which is one reason to encrypt disks.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `pvs` / `vgs` / `lvs` | Summaries |
| `pvcreate DEV` | Prepare a device |
| `vgcreate -s 8M VG DEV` | Create a group with 8 MiB extents |
| `vgextend VG DEV` | Add space to a group |
| `lvcreate -n LV -L 500M VG` | Create by size |
| `lvcreate -n LV -l 50 VG` | Create by number of extents |
| `lvextend -r -L +200M VG/LV` | Grow the volume **and** its filesystem |
| `lvremove` / `vgremove` / `pvremove` | Remove, in that order |
| `mkswap DEV` / `swapon -a` / `swapon --show` | Create / enable / list swap |

`-L +200M` adds 200 MiB. `-L 200M` sets the total to 200 MiB. `-l 100%FREE` uses all remaining space.

## 4. Demonstration

Uses the empty second practice disk, `/dev/vdc`. Check `lsblk -f` first.

```bash
sudo parted -s /dev/vdc mklabel gpt
sudo parted -s /dev/vdc mkpart pv1 1MiB 1025MiB
sudo parted -s /dev/vdc mkpart pv2 1025MiB 1537MiB
sudo parted -s /dev/vdc mkpart swap 1537MiB 1793MiB
sudo udevadm settle
sudo pvcreate /dev/vdc1
sudo vgcreate -s 8M vglab /dev/vdc1
sudo lvcreate -n lvdata -l 50 vglab          # 50 x 8 MiB = 400 MiB
sudo mkfs.xfs /dev/vglab/lvdata
sudo mkdir -p /mnt/lvdata
echo '/dev/vglab/lvdata /mnt/lvdata xfs defaults 0 0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload && sudo mount -a
```

Grow it while mounted:

```bash
sudo vgextend vglab /dev/vdc2
sudo lvextend -r -L +600M vglab/lvdata
df -h /mnt/lvdata
```

Add swap:

```bash
sudo mkswap -L labswap /dev/vdc3
echo 'LABEL=labswap none swap defaults 0 0' | sudo tee -a /etc/fstab
sudo swapon -a
swapon --show
```

## 5. Hands-on practice

1. Snapshot, then complete the demonstration.
2. Put a file in `/mnt/lvdata`, extend by another 100 MiB, and confirm the file is intact.
3. Create `lvdocs` with ext4 using the remaining space, and mount it by UUID.
4. Reboot and check the mounts and swap.
5. Remove `lvdocs` cleanly: unmount, delete the fstab line, `lvremove`.

## 6. Verification

- [ ] `vgs -o +vg_extent_size vglab` shows 8 MiB extents.
- [ ] `df -h` shows the new size, not just `lvs`.
- [ ] `swapon --show` still lists the swap after a reboot.

## 7. Check yourself

1. You extended the LV but `df` shows the old size. Why?
2. What size is 60 extents of 8 MiB?
3. In what order do you remove LVM components?

## 8. Ethics and safety note

Work only on practice disks. Back up real data before any storage change, including one that should be safe.

## 9. Documentation

Commit with `rhcsa: complete module 10 (lvm and swap)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `insufficient free space` | Rounding, or a full VG | Check `vgs`; use `-l 100%FREE` or `vgextend` |
| `lvextend` ran without `-r` | Filesystem not grown | `xfs_growfs MOUNTPOINT` or `resize2fs DEVICE` |
| `signature detected` prompt | Old data on the device | Confirm it is the right device before accepting |

## Further reading

- `man 7 lvm`, `man lvextend`, `man swapon`

## Answers

1. The filesystem was not grown. Use `-r`, or the filesystem's own tool.
2. 480 MiB.
3. Unmount and remove the fstab entry, then LV, VG, and PV.
