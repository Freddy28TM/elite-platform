---
title: Hard Links, Symbolic Links, and Inodes
status: draft
level: beginner
time: 75 min
created: 2026-11-25
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-04-moving-and-removing]
tools: [ln, stat, ls, find, readlink]
lab-safe: yes
---

# Part 05: Hard Links, Symbolic Links, and Inodes

> After this lesson you can create both kinds of links, tell them apart at a glance, and explain what happens to each when the original is deleted. The RHCSA objective is "create hard and soft links".

## 1. Concept

A file on disk has two separate parts:

- the **inode**: a record holding the permissions, owner, size, timestamps, and where the data blocks are;
- one or more **names** (directory entries) that point to that inode.

A **hard link** is a second name for the **same inode**. Both names are equally "the file". The inode keeps a **link count**; the data is freed only when the count reaches 0 and no process has the file open.

A **symbolic link** (symlink, soft link) is a tiny separate file whose content is a **path**. Following it means "go look at that path". If the path is gone, the link **dangles**.

| | Hard link | Symbolic link |
|---|-----------|---------------|
| Points to | The inode | A path (text) |
| Original deleted | Data survives (other name still works) | Link breaks (dangling) |
| Across filesystems | **No** | Yes |
| To a directory | **No** | Yes |
| `ls -l` shows | Same as a normal file (link count goes up) | `l` and `name -> target` |
| Own inode | No (same one) | Yes |

## 2. Why it matters

- **Defender's view:** symlinks are a classic attack path: tricking a privileged program into following a link to a sensitive file. Knowing how they work helps you audit them (`find / -type l`).
- **Attacker's view:** link tricks abuse writable directories and predictable temp-file names.
- **Admin view:** `/etc/alternatives`, library names (`libfoo.so -> libfoo.so.1.2`), and "current" release links all rely on symlinks.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `ln TARGET LINKNAME` | Create a **hard** link |
| `ln -s TARGET LINKNAME` | Create a **symbolic** link |
| `ls -li` | List with inode numbers and link counts |
| `stat FILE` | Full detail: inode, links, times |
| `stat -c '%i %h %n' FILE` | Just inode, link count, name |
| `readlink LINK` | Show where a symlink points |
| `readlink -f LINK` | Show the fully resolved absolute path |
| `find DIR -samefile FILE` | Find every name that shares FILE's inode |

Remember the order: `ln -s TARGET LINKNAME`, the **target comes first**. A relative target in a symlink is resolved from the **link's** directory, not from where you ran `ln`.

## 4. Demonstration

*Real output from a test run. Your inode numbers, user, and dates will differ.*

**One file, one inode, link count 1:**

```text
$ stat docs/notes.txt
  File: docs/notes.txt
  Size: 37        	Blocks: 8          IO Block: 4096   regular file
Device: 254,0	Inode: 811028      Links: 1
Access: (0664/-rw-rw-r--)  Uid: (30033/ student)   Gid: (30033/ student)
...
```

**Add a hard link. Same inode, link count 2:**

```text
$ ln docs/notes.txt docs/notes-hard.txt
$ ls -li docs
total 16
811028 -rw-rw-r-- 2 student student 37 Nov 25 08:05 notes-hard.txt
811028 -rw-rw-r-- 2 student student 37 Nov 25 08:05 notes.txt
811048 -rw-rw-r-- 1 student student 26 Jan 15  2025 report-2026.txt
811033 -rw-rw-r-- 1 student student 33 Nov 25 08:05 tasks.txt
$ find ~/rhcsa-lab/m03 -samefile docs/notes.txt
/home/student/rhcsa-lab/m03/docs/notes-hard.txt
/home/student/rhcsa-lab/m03/docs/notes.txt
```

The first column is the inode number, the third is the link count. They are two names for one file; there is no "original".

**Delete one name, the data survives:**

```text
$ echo original > demo/orig.txt; ln demo/orig.txt demo/hard.txt; echo added >> demo/hard.txt; cat demo/orig.txt
original
added
$ rm demo/orig.txt; cat demo/hard.txt; stat -c "link count: %h" demo/hard.txt
original
added
link count: 1
```

Writing through one name changed what the other name shows, because it is the same file.

**A symbolic link:**

```text
$ cd logs; ln -s app.log current.log; ls -l; cat current.log; cd ..
total 4
-rw-rw-r-- 1 student student 36 Nov 25 08:05 app.log
lrwxrwxrwx 1 student student  7 Nov 25 08:05 current.log -> app.log
INFO start
INFO ready
WARN disk 80%
$ readlink logs/current.log
app.log
```

Note the `l` at the start, the `->`, and the size `7`: that is the length of the text `app.log`, the path stored inside the link.

**Delete the target, the symlink dangles:**

```text
$ echo data > demo/target.txt; ln -s target.txt demo/soft.txt; cat demo/soft.txt
data
$ rm demo/target.txt; cat demo/soft.txt
cat: demo/soft.txt: No such file or directory
$ ls -l demo/soft.txt
lrwxrwxrwx 1 student student 10 Nov 25 08:05 demo/soft.txt -> target.txt
```

The link still exists; what it points to does not. (Most terminals color a dangling link red.)

**What hard links cannot do:**

```text
$ ln docs demo/docs-hard
ln: docs: hard link not allowed for directory
$ ln /etc/hostname /dev/shm/hostname-hard
ln: failed to create hard link '/dev/shm/hostname-hard' => '/etc/hostname': Invalid cross-device link
$ ln -s ../docs demo/docs-link; ls demo/docs-link
notes-hard.txt
notes.txt
report-2026.txt
tasks.txt
$ readlink -f demo/docs-link
/home/student/rhcsa-lab/m03/docs
```

Hard links stop at directories and at filesystem boundaries; symlinks do not. (Which of your directories sit on which filesystem is shown by `df`, covered in module 09.)

**A trap: some programs break hard links.** `sed -i` and many editors write a **new file** and rename it over the old one:

```text
$ echo hello > h1.txt; ln h1.txt h2.txt; ls -li h1.txt h2.txt
811142 -rw-rw-r-- 2 student student 6 Nov 25 08:06 h1.txt
811142 -rw-rw-r-- 2 student student 6 Nov 25 08:06 h2.txt
$ sed -i "s/hello/hola/" h1.txt; ls -li h1.txt h2.txt; cat h2.txt
811143 -rw-rw-r-- 1 student student 5 Nov 25 08:06 h1.txt
811142 -rw-rw-r-- 1 student student 6 Nov 25 08:06 h2.txt
hello
```

After the edit, the names have different inodes and different content. They are no longer linked. Appending with `>>` (as above) keeps the link.

## 5. Hands-on practice

Work in `~/rhcsa-lab/m03`.

1. **Task E.** Create a hard link `docs/notes-hard.txt` to `docs/notes.txt`. Confirm both names show the same inode and a link count of 2.
2. **Task F.** In `logs`, create a symbolic link `current.log` that points to `app.log`. Use a **relative** target.
3. In `demo`, create a file, a hard link, and a symlink to it. Delete the original name. Which of the two still works, and why?
4. Make a symlink to the **directory** `docs` and `cd` into it. Run `pwd`, then `pwd -P`. What is the difference?
5. Run `find ~ -xdev -type l 2>/dev/null | head` to list some symlinks on your system. Pick one and `readlink -f` it.

Check your work: `m03 check 5`

## 6. Verification

- [ ] `m03 check 5` shows two `[ OK ]` lines.
- [ ] I can explain inode and link count in my own words.
- [ ] I can say why a hard link to a directory or across filesystems is not allowed.
- [ ] I can recognize a symbolic link in `ls -l` output.

## 7. Check yourself

1. A file has link count 3. You remove one name. What is the link count now, and is the data still there?
2. Which kind of link survives deleting the original file?
3. What does the number `7` mean in `lrwxrwxrwx 1 student student 7 ... current.log -> app.log`?
4. You run `ln -s docs shortcut` in `/tmp`, but `docs` is in your home directory. Why does `ls shortcut/` fail?
5. How can you list every name for one file?

## 8. Ethics and safety note

Creating symlinks in shared or world-writable directories (like `/tmp`) can be used to attack other users' processes. Practice only in your own lab folder, and never plant links on systems you do not own.

## 9. Documentation

Add a short table "hard vs soft" in your own words to `notes/lesson-notes.md`, then:

```bash
git add -A && git commit -m "rhcsa: complete module 03 part 05 (links and inodes)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Symlink says "No such file or directory" but the link is there | Dangling, or a relative target resolved from the wrong place | `readlink LINK`, then check that path from the **link's** directory |
| `ln: failed to create hard link ... Invalid cross-device link` | Different filesystems | Use `ln -s` |
| `ln: ... File exists` | The link name is already taken | Pick another name, or remove the old one |
| Link count did not change after editing | The editor replaced the file | Edit in place with `>>`, or relink |

## Further reading

- `man ln`, `man 7 symlink`, `man stat`

## Answers

1. Link count is 2 and the data is still there (it is freed only when the count reaches 0 and nothing has it open).
2. A hard link. A symbolic link breaks.
3. It is the length in bytes of the stored path, `app.log` (7 characters).
4. The relative target `docs` is resolved from the link's directory (`/tmp`), where no `docs` exists. Use an absolute target (`ln -s ~/docs shortcut`) or a correct relative path.
5. `find / -xdev -samefile FILE` (or `find / -xdev -inum NUMBER` using the inode number from `ls -i`).
