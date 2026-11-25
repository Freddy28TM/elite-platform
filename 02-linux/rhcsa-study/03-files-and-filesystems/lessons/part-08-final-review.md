---
title: Module 03 Final Review
status: draft
level: beginner
time: 60 min
created: 2026-11-25
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-07-editing-text-and-documentation]
tools: [all of module 03]
lab-safe: yes
---

# Part 08: Final Review

> Prove you can do the whole module without looking at the lessons. If you can finish the timed tasks below in the time limit with `m03 check` all green, move on to Module 04.

## 1. Command summary

| Area | Commands |
|------|----------|
| Navigate | `pwd` `cd` `ls -lahtR` `ls -d` |
| Create / copy | `mkdir -p` `touch` `cp -a` `cp -r` `cp -p` |
| Move / remove | `mv` `rm -i` `rm -r` `rmdir` `rm --` |
| Links | `ln` `ln -s` `ls -li` `stat` `readlink -f` `find -samefile` |
| Archives | `tar -czf/-cjf/-cJf` `tar -tf` `tar -xf -C DIR` `gzip` `bzip2` `xz` |
| Edit | `vim` (`i` `Esc` `:wq` `:q!` `dd` `yy` `p` `u` `/`) `nano` |
| Documentation | `man` `man -k` `info` `--help` `help` `type` `/usr/share/doc` |

## 2. Timed tasks (exam style)

Reset first (`cd ~; m03 reset; m03 setup`). Allowed: man pages and `--help` only. Target: **15 minutes** for all.

1. Create `projects/alpha/{src,docs,tests}` in one command.
2. Copy `docs` into `backup/` keeping timestamps.
3. Rename `docs/todo.txt` to `docs/tasks.txt`.
4. Remove `logs/app.log.1`, keep `logs/app.log`.
5. Make `docs/notes-hard.txt` a hard link to `notes.txt`.
6. Make `logs/current.log` a symbolic link to `app.log`.
7. Create `backup.tar.gz` from `docs`, and unpack it into a new `restore/` directory.
8. Edit `docs/report-2026.txt` so line 2 is `Status: reviewed`.

Run `m03 check`. All nine checks should pass.

Stretch (no checker): create `backup.tar.xz` of `logs` and verify with `tar -tf`; find every name that shares the inode of `notes.txt`; list files in `/usr/share/doc` older than 30 days using `find`.

## 3. Quiz

1. Which character starts a symbolic link line in `ls -l`?
2. What does `cp -a` preserve that `cp -r` does not guarantee?
3. Why can a hard link not cross filesystems?
4. What does `rm -f` do to the exit status of a missing file?
5. Which flag extracts into another directory?
6. Which tar flag means bzip2?
7. How do you discard edits and quit vim?
8. Where do you look for a command's file format description, and how?
9. What protects `rm -rf "$DIR"/*` from an empty variable?
10. You edit a hard-linked file with `sed -i`. What happens to the link?

## 4. Map to the RHCSA (EX200, RHEL 10) objectives

| Objective (Essential tools) | Covered in |
|-----------------------------|------------|
| Archive, compress, unpack, uncompress files (tar, gzip, bzip2) | Part 06 |
| Create and edit text files | Part 07 |
| Create, delete, copy, and move files and directories | Parts 03, 04 |
| Create hard and soft links | Part 05 |
| Locate, read, and use system documentation (man, info, /usr/share/doc) | Part 07 |
| List, set, and change standard ugo/rwx permissions | Module 04 |
| Access remote systems using SSH | Module 08 |

Check the live objectives at redhat.com/training/courses/ex200/examobjective before you sit the exam; they change.

## 5. What is next

From Module 04 onward you use the **Rocky Linux 10 VM** from `00-orientation/lab-zero-rhel-vm.md`. Users, permissions, SELinux, firewalld and dnf behave differently from Parrot (Debian), so practicing there matters. Before you start Module 04, take a VM snapshot named `clean-install`.

## Answers

1. `l`.
2. Permissions, ownership (as root), timestamps, symbolic links as links, and extended attributes.
3. A hard link is a directory entry pointing at an inode number; inode numbers are only meaningful inside one filesystem.
4. `rm` reports an error and returns 1; `rm -f` returns 0.
5. `-C DIR`, placed before any member names.
6. `j` (`-cjf`).
7. `Esc`, then `:q!`.
8. `man 5 NAME`.
9. `"${DIR:?}"` aborts if it is empty or unset.
10. It breaks: `sed -i` writes a new file, so the names end up on different inodes.
