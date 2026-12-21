---
title: Digital Forensics Basics
status: draft
level: intermediate
time: 100 min
created: 2026-12-19
prerequisites: [07-blue-team/04-incident-response]
tools: [dd, sha256sum, sleuthkit, volatility3]
lab-safe: yes
---

# Digital Forensics Basics

> After this lesson you can copy evidence without changing it, recover a deleted file, and describe how memory is examined.

## 1. Concept

Forensics is careful archaeology: record where everything was before you touch it, and work on a copy. An **image** is an exact copy of a disk. A **hash** is its fingerprint, proving the copy has not changed. **Chain of custody** is the record of who held the evidence and when.

## 2. Why it matters

- **Defender's view:** sound evidence shows what really happened, and stands up to questions.
- **Attacker's view:** deleting a file often removes only its name, not its contents.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `dd if=SRC of=IMG bs=4M conv=noerror,sync status=progress` | Copy a device |
| `sha256sum FILE` | Fingerprint |
| `mmls IMG` | List partitions |
| `fls -r IMG` | List files, including deleted ones (`*`) |
| `icat IMG INODE` | Extract by inode |
| `mactime -b BODY` | Build a timeline from `fls -m` output |
| `vol -f MEM linux.pslist` | List processes in a Linux memory image (Volatility 3) |

## 4. Demonstration

A practice image in an ordinary file, with no real disk involved:

```bash
sudo apt install sleuthkit dosfstools mtools
mkdir -p ~/bluelab/forensics && cd ~/bluelab/forensics
truncate -s 16M evidence.img
mkfs.vfat evidence.img
echo 'meeting at noon' > note.txt
mcopy -i evidence.img note.txt ::note.txt
mdel -i evidence.img ::note.txt
sha256sum evidence.img | tee evidence.sha256
cp evidence.img working.img && chmod 400 evidence.img
fls -r working.img
```

The deleted file appears with a `*`, its first letter often replaced by `_`, and an inode number:

```bash
icat -r working.img INODE
sha256sum -c evidence.sha256
```

The contents return, and the original's hash is unchanged.

For a real disk, use a hardware write blocker or mount nothing, and image it with a tool that records hashes. On SSDs, TRIM often erases deleted data for good.

### Memory

Memory holds running processes, connections, and sometimes keys. For a libvirt lab VM, the host can save it without touching the guest: `virsh dump VM FILE --memory-only`. Volatility 3 needs symbols matching the exact Linux kernel, so prepare them before you need them.

## 5. Hands-on practice

1. Complete the demonstration and recover the note.
2. Create a second image, add three files, delete two, and recover both.
3. Change one byte of `working.img` and compare the hashes.
4. Build a timeline with `fls -m / -r` and `mactime`.
5. Write a chain-of-custody entry: item, hash, who, when, where stored.

## 6. Verification

- [ ] The original image still matches its hash.
- [ ] I recovered a file that a normal listing does not show.

## 7. Check yourself

1. Why work on a copy?
2. Does a matching hash prove when a file was made?
3. Why can recovery fail on an SSD?

## 8. Ethics and safety note

Examine only devices you own or have written authority to examine. Expect private material, look only at what your question needs, and stop and seek advice if you find something outside your scope.

## 9. Documentation

Commit notes, never images: `blueteam: complete lesson 05 (forensics)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `Cannot determine file system type` | Image has a partition table | Use `mmls`, then `-o OFFSET` |
| Recovered file is damaged | Space was reused | Note it; partial recovery is normal |

## Further reading

- NIST SP 800-86, the Sleuth Kit and Volatility 3 documentation

## Answers

1. So the original remains available and unchanged.
2. No. It shows only that the contents are identical.
3. TRIM may have cleared the blocks.
