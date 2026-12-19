---
title: Snapshots, Backups, and Rebuilds
status: draft
level: beginner
time: 60 min
created: 2026-12-19
prerequisites: [09-infrastructure/02-isolated-lab-network]
tools: [virsh, qemu-img, sha256sum]
lab-safe: yes
---

# Snapshots, Backups, and Rebuilds

> After this lesson you can undo a broken exercise in a minute, and rebuild the lab if the disk fails.

## 1. Concept

A **snapshot** is a bookmark in the same book. A **backup** is a second copy in another building. If the book burns, the bookmark burns too. A **rebuild** recreates the machine from written steps.

## 2. Why it matters

- **Defender's view:** a backup you have not restored is only a hope.
- **Attacker's view:** ransomware looks for connected backups first.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `virsh snapshot-create-as VM NAME "why"` | Create |
| `virsh snapshot-list VM --tree` | List |
| `virsh snapshot-revert VM NAME` | Go back; **later changes are lost** |
| `virsh snapshot-delete VM NAME` | Delete |
| `virsh dumpxml VM > VM.xml` | Save the VM's definition |
| `qemu-img convert -O qcow2 -c SRC DST` | Compact copy of a disk |
| `qemu-img check FILE` | Check a disk image |

## 4. Demonstration

With the VM shut down:

```bash
export LIBVIRT_DEFAULT_URI=qemu:///system
VM=rhcsa-lab
DEST=/data/backups/vms/$VM-$(date +%F)
virsh domstate "$VM"                      # must say: shut off
virsh domblklist "$VM"                    # shows the disk paths
mkdir -p "$DEST"
virsh dumpxml "$VM" > "$DEST/$VM.xml"
qemu-img convert -p -O qcow2 -c /data/vm-images/libvirt/$VM.qcow2 "$DEST/$VM.qcow2"
qemu-img check "$DEST/$VM.qcow2"
(cd "$DEST" && sha256sum "$VM.xml" "$VM.qcow2" > SHA256SUMS)
```

The copy holds the current state, not the older internal snapshots. `/data` is the same physical disk, so also copy `$DEST` to an external, encrypted drive.

| What | Keep | Why |
|------|------|-----|
| `clean-install` snapshot | Always | Starting point |
| Pre-lab snapshot | Until the lab is done | Undo |
| Full backup | Last two | Disk failure |

## 5. Hands-on practice

1. Snapshot, delete a file in `/etc`, then revert and confirm it returns.
2. Make a backup and verify its checksums.
3. Test a restore: create a new VM from the copy with `virt-install --import` under another name, and boot it on the isolated network.
4. Time a full rebuild from `lab-zero-rhel-vm.md`, and correct any unclear step.

## 6. Verification

- [ ] The restored copy boots.
- [ ] I know how long a rebuild takes.
- [ ] A copy exists away from this machine.

## 7. Check yourself

1. Why is a snapshot not a backup?
2. Why shut the VM down first?

## 8. Ethics and safety note

VM images contain password hashes and keys. Encrypt backups and never publish them. Check the name before you revert or delete.

## 9. Documentation

Commit with `infra: complete lesson 03 (snapshots and backups)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Disk fills up | Many old snapshots | Delete those you no longer need |
| Restored VM conflicts with the original | Same name, UUID, or MAC | Import as a new VM |

## Further reading

- `man virsh`, `man qemu-img`

## Answers

1. It lives in the same file on the same disk.
2. So the copied disk is consistent.
