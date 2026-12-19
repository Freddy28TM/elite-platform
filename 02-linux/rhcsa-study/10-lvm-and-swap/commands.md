# Module 10: LVM and Swap - Commands

Taken from the lessons, which explain each one.

## Logical Volumes and Swap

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
