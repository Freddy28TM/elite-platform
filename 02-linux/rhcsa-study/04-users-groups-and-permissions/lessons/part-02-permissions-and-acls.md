---
title: Permissions, Special Bits, umask, and ACLs
status: draft
level: beginner
time: 90 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/04-users-groups-and-permissions/lessons/part-01-users-groups-and-sudo]
tools: [chmod, chown, umask, getfacl, setfacl, namei]
lab-safe: yes
---

# Part 02: Permissions, Special Bits, umask, and ACLs

> After this lesson you can set permissions two ways, build a shared group directory, and work out why access is denied.

## 1. Concept

Each file has one owner, one group, and three sets of `rwx`: **u**ser, **g**roup, **o**thers. The kernel uses the **first set that matches you** and stops. An owner with no read bit is denied even if others may read.

| Bit | On a file | On a directory |
|-----|-----------|----------------|
| `r` (4) | Read contents | List names |
| `w` (2) | Change contents | Create, rename, delete entries |
| `x` (1) | Execute | Enter and reach what is inside |

| Special bit | Effect |
|-------------|--------|
| setuid (4000) | Program runs as the file's owner |
| setgid (2000) | On a directory, new files inherit its group |
| sticky (1000) | On a directory, only an entry's owner, the directory's owner, or root may delete it (`/tmp`) |

An **ACL** (access control list) adds rules for extra named users or groups.

## 2. Why it matters

- **Defender's view:** world-writable files and unexpected setuid programs belong in every baseline check.
- **Attacker's view:** one writable script run by root can give away the whole machine.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `chmod 640 FILE` | Set an exact mode |
| `chmod u+x,o-r FILE` | Change selected bits |
| `chmod -R u=rwX,g=rX,o= DIR` | Recursive; capital `X` adds execute only to directories and files already executable |
| `chown USER:GROUP FILE` | Change owner and group |
| `umask 027` | Remove these bits from new files |
| `setfacl -m u:alice:rw FILE` | Add an ACL entry |
| `setfacl -m d:g:ops:rwx DIR` | Default ACL, inherited by new entries |
| `setfacl -x u:alice FILE` / `-b` | Remove one entry / all entries |
| `getfacl FILE` | Show the ACL |
| `namei -l PATH` | Show permissions on every path component |

New files start from 666 and directories from 777; the umask bits are then removed. With `027`, files are 640 and directories 750.

## 4. Demonstration

*Illustrative output.*

```text
$ sudo mkdir /srv/ops
$ sudo chown root:ops /srv/ops
$ sudo chmod 2770 /srv/ops
$ ls -ld /srv/ops
drwxrws---. 2 root ops 6 Dec 19 10:00 /srv/ops
```

The `s` in the group position is setgid. The trailing `.` means the file has an SELinux context; a `+` there means an ACL.

```text
$ sudo setfacl -m u:alice:rx /srv/ops
$ getfacl -p /srv/ops
# file: /srv/ops
# owner: root
# group: ops
# flags: -s-
user::rwx
user:alice:r-x
group::rwx
mask::rwx
other::---
```

The **mask** caps named users, named groups, and the owning group. Running `chmod g=` later changes the mask, and so can quietly disable ACL entries.

## 5. Hands-on practice

1. Build `/srv/ops` as above. As `bob`, create a file and confirm its group is `ops`.
2. Add a default ACL giving `alice` read access, create another file, and check it with `getfacl`.
3. Create `/srv/drop` with mode 1777. Confirm `alice` cannot delete `bob`'s file there.
4. Set `umask 027` in a shell and create a file and a directory. Predict the modes first.
5. Break and repair: run `sudo chmod 700 /srv/ops`, watch `bob` fail, find the cause with `namei -l`, and fix it.
6. List setuid programs: `sudo find / -xdev -perm -4000 -type f`.

## 6. Verification

- [ ] Files created in `/srv/ops` belong to group `ops`.
- [ ] `getfacl` shows the inherited entry for `alice`.
- [ ] I predicted 640 and 750 for umask 027.

## 7. Check yourself

1. What mode is `rwxr-x---`?
2. A file is 644, but a user gets "Permission denied". What should you check?
3. Who can delete a file: someone who can write to it, or someone who can write to its directory?
4. What does `#effective:r--` mean in `getfacl` output?

## 8. Ethics and safety note

Never run a recursive `chmod` or `chown` on `/`, `/etc`, or `/usr`. `chmod 777` is not a fix; it hides the cause and opens the file to everyone.

## 9. Documentation

Commit with `rhcsa: complete module 04 part 02 (permissions and ACLs)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Mode looks right, access denied | A parent directory lacks `x` | `namei -l PATH` |
| Everything looks right, still denied | SELinux | Module 12: `ls -Z`, `ausearch -m AVC` |
| ACL entry has no effect | Mask too narrow | `setfacl -m m::rwx PATH` |

## Further reading

- `man chmod`, `man 5 acl`, `man setfacl`

## Answers

1. 750.
2. Execute permission on every parent directory, then ACLs and SELinux.
3. Someone who can write to and enter the directory, subject to the sticky bit.
4. The mask reduces that entry to read-only.
