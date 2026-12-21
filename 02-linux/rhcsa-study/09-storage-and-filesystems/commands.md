# Module 09: Storage and Filesystems - Commands

Taken from the lessons, which explain each one.

## Partitions, Filesystems, and fstab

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

## NFS Mounts and autofs

| Command | What it does |
|---------|--------------|
| `dnf install nfs-utils autofs` | Install the tools |
| `exportfs -rav` | Re-read `/etc/exports` (server) |
| `showmount -e HOST` | List exports, if the server allows it |
| `mount -t nfs HOST:/PATH DIR` | Mount by hand |
| `systemctl enable --now autofs` | Start on-demand mounting |
| `systemctl reload autofs` | Re-read the maps |
