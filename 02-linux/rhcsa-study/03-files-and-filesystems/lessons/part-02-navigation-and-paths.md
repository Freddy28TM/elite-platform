---
title: Navigation, Paths, and Reading ls
status: draft
level: beginner
time: 60 min
created: 2026-11-25
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-01-fhs]
tools: [pwd, cd, ls]
lab-safe: yes
---

# Part 02: Navigation, Paths, and Reading `ls`

> After this lesson you can move anywhere in the filesystem with absolute and relative paths, and read every column of `ls -l` without guessing.

## 1. Concept

Linux has one tree of directories that starts at `/` (the **root directory**). Every file has a **path**: the list of directories you pass through to reach it.

- An **absolute path** starts at `/` and works from anywhere: `/home/student/rhcsa-lab/m03/docs`.
- A **relative path** starts from where you are now (your **current working directory**): `docs`, `../logs`.

Four shortcuts to memorize:

| Shortcut | Meaning |
|----------|---------|
| `.` | The current directory |
| `..` | The parent directory (one level up) |
| `~` | Your home directory (`/home/<you>`) |
| `-` | With `cd`: the directory you were in before |

Analogy: an absolute path is a full street address; a relative path is "two doors down on the left" and only makes sense from where you are standing.

## 2. Why it matters

- **Defender's view:** logs, configs, and evidence live at known paths. You cannot investigate what you cannot find.
- **Attacker's view:** after landing on a machine, the first minutes are `pwd`, `ls -la`, and `cd` into interesting places. Hidden files (names starting with `.`) often hold keys and history.
- **Exam view:** every RHCSA task starts with "where am I and what is here?" Fast, accurate navigation saves minutes.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `pwd` | Print the current directory |
| `cd DIR` | Change directory (`cd` alone goes home) |
| `ls` | List a directory |
| `ls -l` | Long listing: type, permissions, owner, size, date |
| `ls -a` | Include hidden files (names starting with `.`) |
| `ls -lh` | Sizes in human units (K, M, G) |
| `ls -lt` | Newest first (add `-r` to reverse) |
| `ls -R` | Recurse into subdirectories |
| `ls -d PATH` | Show the directory itself, not its contents |
| `echo $?` | Print the exit status of the last command (0 = success) |

## 4. Demonstration

*Outputs below are from a real test run on a Linux system with a user named `student`. Your user name, dates, and sizes will differ.*

Create the practice area first (from the module folder):

```bash
cd ~/cybersecurity/elite-platform/02-linux/rhcsa-study/03-files-and-filesystems
./commands/files-lab.sh setup
echo "alias m03='$PWD/commands/files-lab.sh'" >> ~/.bashrc && source ~/.bashrc
```

After this, `m03 check` runs the lab checker from any directory. (On a VM, copy `files-lab.sh` there with `scp` and point the alias at it.)

**Where am I, what is here?**

```text
$ cd ~/rhcsa-lab/m03
$ pwd
/home/student/rhcsa-lab/m03
$ ls
docs
images
logs
$ ls -l docs
total 12
-rw-rw-r-- 1 student student 37 Nov 25 08:05 notes.txt
-rw-rw-r-- 1 student student 26 Nov 25 08:05 report-2026.txt
-rw-rw-r-- 1 student student 33 Nov 25 08:05 todo.txt
```

**Reading one line of `ls -l`:**

```text
-rw-rw-r-- 1 student student 37 Nov 25 08:05 notes.txt
│└──┬───┘  │ │       │       │  │            └─ name
│   │      │ │       │       │  └─ last modified
│   │      │ │       │       └─ size in bytes
│   │      │ │       └─ group
│   │      │ └─ owner
│   │      └─ link count (lesson 05)
│   └─ permissions: owner rw-, group rw-, others r--
└─ type: - file, d directory, l symbolic link
```

On RHEL-family systems with SELinux you will see a dot after the permissions (`-rw-rw-r--.`). It means the file has an SELinux context; module 12 explains it. A `+` instead means an ACL.

**Moving around:**

```text
$ cd docs; pwd; cd ..; pwd
/home/student/rhcsa-lab/m03/docs
/home/student/rhcsa-lab/m03
$ cd logs; cd -
/home/student/rhcsa-lab/m03
$ cd /usr/share; cd ../lib; pwd
/usr/lib
$ cd ~; pwd
/home/student
```

`cd -` prints where it took you. `cd ../lib` from `/usr/share` means "up to `/usr`, then into `lib`".

**Hidden files, directories, and the root layout:**

```text
$ ls -la logs
total 16
drwxrwxr-x 2 student student 4096 Nov 25 08:05 .
drwxrwxr-x 5 student student 4096 Nov 25 08:05 ..
-rw-rw-r-- 1 student student   36 Nov 25 08:05 app.log
-rw-rw-r-- 1 student student   29 Nov 25 08:05 app.log.1
$ ls -d ~/rhcsa-lab/m03/*/
/home/student/rhcsa-lab/m03/docs/
/home/student/rhcsa-lab/m03/images/
/home/student/rhcsa-lab/m03/logs/
$ ls -ld /bin /sbin
lrwxrwxrwx 1 root root 7 Nov 19 21:58 /bin -> usr/bin
lrwxrwxrwx 1 root root 8 Nov 19 21:58 /sbin -> usr/sbin
```

`.` and `..` appear only with `-a`. On modern distributions `/bin` and `/sbin` are symbolic links into `/usr` (you met this in part 01).

**Newest first, and a failing command:**

```text
$ ls -lt logs
total 8
-rw-rw-r-- 1 student student 36 Nov 25 08:05 app.log
-rw-rw-r-- 1 student student 29 Nov 23 08:05 app.log.1
$ ls ~/rhcsa-lab/m03/nope; echo "exit status: $?"
ls: cannot access '/home/student/rhcsa-lab/m03/nope': No such file or directory
exit status: 2
```

Exit status `0` means success; anything else means failure. Scripts (module 16) depend on this.

## 5. Hands-on practice

Target: your own practice folder only.

1. Run the setup commands from section 4.
2. From `~/rhcsa-lab/m03/docs`, go to `images` with **one** `cd` command using a relative path. (Write the command in your notes.)
3. From anywhere, go to `logs` with **one** `cd` command using an absolute path.
4. List all files in your home directory including hidden ones. Name three hidden files you find.
5. Which file in `logs` was modified most recently? Use `ls` with the right flag, do not guess.
6. Run `ls -ld /bin`. What does the first character tell you?
7. Run `ls /nonexistent; echo $?`. What number do you get, and what does it mean?

## 6. Verification

- [ ] I can say, for any path, whether it is absolute or relative.
- [ ] I can explain `.`, `..`, `~`, and `cd -`.
- [ ] I can read type, permissions, owner, group, size, and date from an `ls -l` line.
- [ ] `m03 check` runs (all items fail for now; that is expected until parts 03 to 07).

## 7. Check yourself

1. You are in `/var/log`. What is the absolute path after `cd ../../etc`?
2. What is the difference between `ls -l /etc` and `ls -ld /etc`?
3. What does a leading `d` in `drwxr-xr-x` mean? A leading `l`?
4. Why does `ls` not show `.bashrc`, and how do you see it?
5. A command returns exit status `0`. Did it succeed or fail?

## 8. Ethics and safety note

This lesson only reads. Do not browse other users' home directories on shared systems out of curiosity; on a system you do not own, that is exactly the kind of access you need permission for. See `01-docs/ETHICS-AND-LEGAL.md`.

## 9. Documentation

Add your answers to `notes/lesson-notes.md` in this module, then commit:

```bash
git add -A && git commit -m "rhcsa: complete module 03 part 02 (navigation and paths)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `cd: no such file or directory` | Typo, or relative path from the wrong place | Run `pwd`, then `ls`, then retype |
| `ls` shows nothing | Directory is empty, or only hidden files | Use `ls -la` |
| `m03: command not found` | Alias not loaded in this terminal | `source ~/.bashrc` |
| `setup` says "Already exists" | You ran it before | `m03 reset` (asks first), then `m03 setup` |

## Further reading

- `man ls`, `man bash` (search for "Tilde Expansion")
- `man hier` for the standard directory layout

## Answers

1. `/etc` (up from `/var/log` to `/var`, up to `/`, then into `etc`).
2. `ls -l /etc` lists what is **inside** `/etc`; `ls -ld /etc` shows `/etc` itself.
3. `d` is a directory; `l` is a symbolic link.
4. Names starting with a dot are hidden; use `ls -a`.
5. It succeeded.
