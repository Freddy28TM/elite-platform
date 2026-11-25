---
title: Creating and Copying Files and Directories
status: draft
level: beginner
time: 75 min
created: 2026-11-25
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-02-navigation-and-paths]
tools: [mkdir, touch, cp]
lab-safe: yes
---

# Part 03: Creating and Copying Files and Directories

> After this lesson you can create nested directory trees in one command, copy files and whole directories correctly, and use wildcards and brace expansion to avoid typing the same thing twice.

## 1. Concept

- `mkdir` creates directories. `touch` creates an empty file (or updates a file's timestamp).
- `cp` copies. Copying a **directory** needs `-r` (recursive), or better `-a` (archive), which also keeps permissions, timestamps, and symbolic links.
- The **shell** (bash), not the command, expands wildcards. `*.txt` becomes a list of file names before `ls` or `cp` ever runs. That is called **globbing**.
- **Brace expansion** generates strings: `{a,b}` becomes `a b`, `{1..5}` becomes `1 2 3 4 5`. It does not look at files at all.

Where a copy lands depends on whether the target exists: if the target is an existing directory, the copy goes **inside** it; if not, the copy **becomes** the target.

## 2. Why it matters

- **Defender's view:** you take copies of configs and logs before changing or analyzing them, and `cp -a` keeps the evidence's timestamps intact.
- **Attacker's view:** staging directories and copying tools or loot is routine. A command that copies a whole tree and keeps timestamps is quieter than one that stamps everything "now".
- **Exam view:** "create this directory structure and copy these files" is the most common beginner task.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `mkdir DIR` | Create a directory |
| `mkdir -p A/B/C` | Create the whole chain; no error if it exists |
| `touch FILE` | Create an empty file, or update its timestamp |
| `cp SRC DEST` | Copy a file |
| `cp -r DIR DEST` | Copy a directory recursively |
| `cp -a DIR DEST` | Copy a directory and preserve permissions, times, links |
| `cp -p SRC DEST` | Preserve mode, ownership, and timestamps for a file |
| `cp -v` | Verbose: say what was copied |
| `cp -i` | Ask before overwriting |
| `cp --update=none` | Never overwrite (the old spelling is `-n`) |

Wildcards: `*` any characters, `?` exactly one, `[ab]` one of the listed characters. Braces: `{x,y}` and `{1..9}`.

## 4. Demonstration

*Real output from a test run. Your names, dates, and sizes will differ.*

**Make directories. Notice the first error, then the fix:**

```text
$ mkdir demo
$ mkdir demo/a/b
mkdir: cannot create directory ‘demo/a/b’: No such file or directory
$ mkdir -p demo/a/b
$ mkdir -p demo/{x,y}/{p,q}
$ ls -R demo
demo:
a
x
y

demo/a:
b

demo/a/b:

demo/x:
p
q
...
```

`mkdir demo/a/b` failed because `demo/a` did not exist yet. `-p` creates the parents. The brace expansion made `x/p x/q y/p y/q` from a single command.

**Copy a file, and what happens with a directory:**

```text
$ cp docs/notes.txt demo/notes-copy.txt
$ cp -v docs/notes.txt demo/
'docs/notes.txt' -> 'demo/notes.txt'
$ cp docs demo
cp: -r not specified; omitting directory 'docs'
$ cp -r docs demo/docs-r
```

**Where the copy lands (target exists or not):**

```text
$ cp -r src copy1; ls -R copy1        # copy1 does not exist yet
copy1:
a.txt
$ mkdir existing; cp -r src existing; ls -R existing   # existing is a directory
existing:
src

existing/src:
a.txt
```

**`cp` versus `cp -p`: timestamps.**

```text
$ touch -d "2025-01-15 10:00" docs/report-2026.txt
$ cp docs/report-2026.txt demo/r-plain.txt; cp -p docs/report-2026.txt demo/r-p.txt
$ ls -l --time-style=long-iso docs/report-2026.txt demo/r-plain.txt demo/r-p.txt
-rw-rw-r-- 1 student student 26 2025-01-15 10:00 demo/r-p.txt
-rw-rw-r-- 1 student student 26 2026-11-25 08:05 demo/r-plain.txt
-rw-rw-r-- 1 student student 26 2025-01-15 10:00 docs/report-2026.txt
```

The plain copy got today's time. The `-p` copy kept the original time. `-a` does that and more.

**Wildcards and braces:**

```text
$ ls docs/*.txt
docs/notes.txt
docs/report-2026.txt
docs/todo.txt
$ ls images/?.jpg
images/a.jpg
images/b.jpg
$ ls images/*.{jpg,png}
images/a.jpg
images/b.jpg
images/c.png
$ echo {1..5}
1 2 3 4 5
$ echo report-{2025,2026}.txt
report-2025.txt report-2026.txt
$ cd docs; echo *.txt; echo "*.txt"; cd ..
notes.txt report-2026.txt todo.txt
*.txt
```

The last example shows why quotes matter: unquoted `*.txt` was expanded by the shell; quoted, it stayed literal.

On newer coreutils (the test system above has 9.4), `cp -n` prints a warning that its behavior may change. Prefer `cp --update=none` in scripts you want to keep. Check what your RHEL-family VM has with `cp --version`.

## 5. Hands-on practice

Work in `~/rhcsa-lab/m03` (created in part 02). Leave `docs/`, `logs/`, and `images/` as they are, except for the tasks.

1. **Task A.** Create `projects/alpha/src`, `projects/alpha/docs`, and `projects/alpha/tests` with **one** `mkdir` command.
2. **Task B.** Make a directory `backup`, then copy the whole `docs` directory into it so that `backup/docs/notes.txt` exists. Use `cp -a`.
3. Create a throwaway folder `demo` and try each of these, reading every message: `cp docs demo` (what error?), `cp -r docs demo/d1`, `cp -a docs demo/d2`. Compare `ls -l docs demo/d1 demo/d2` timestamps.
4. List only `.jpg` files in `images` using a wildcard. Then list `a.jpg` and `c.png` only, using brackets.
5. Predict the output of `echo img-{a,b,c}-{1,2}.png` before you run it.

Check your work: `m03 check 3`

## 6. Verification

- [ ] `m03 check 3` shows two `[ OK ]` lines.
- [ ] I can explain why `mkdir a/b/c` can fail and `mkdir -p a/b/c` does not.
- [ ] I can say where `cp -r src dest` puts the copy when `dest` exists and when it does not.
- [ ] I can explain the difference between `cp`, `cp -p`, and `cp -a`.

## 7. Check yourself

1. What is the difference between `*` and `?` in a wildcard?
2. What does `cp docs backup` do if `docs` is a directory and you gave no flags?
3. Which command creates `lab/{in,out}/{old,new}` as four directories in one go?
4. Who expands `*.txt`, the shell or `ls`? How can you prove it?
5. Why is `cp -a` better than `cp -r` when you are copying configuration you want to compare later?

## 8. Ethics and safety note

`cp` overwrites silently. Copying over a system file by mistake (for example `cp x /etc/passwd`) can lock you out. Use `-i` or `--update=none` when the destination might exist, and do your practice in the lab folder. Never copy data you are not authorized to hold onto a personal machine.

## 9. Documentation

Record the commands you used for Task A and Task B in `notes/lesson-notes.md`, then:

```bash
git add -A && git commit -m "rhcsa: complete module 03 part 03 (creating and copying)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `mkdir: cannot create directory ... No such file or directory` | A parent directory is missing | Add `-p` |
| `cp: -r not specified; omitting directory` | You copied a directory without `-r` | Use `cp -r` or `cp -a` |
| `cp: cannot create regular file ... Permission denied` | You cannot write there | Check with `ls -ld DEST`; module 04 explains permissions |
| Wildcard matches nothing and the literal `*` shows up | No file matches, so bash passes the pattern as typed | Check spelling and directory with `ls` |

## Further reading

- `man cp`, `man mkdir`
- `man bash`, search for "Brace Expansion" and "Pathname Expansion"

## Answers

1. `*` matches any number of characters (including none); `?` matches exactly one.
2. It refuses and prints `cp: -r not specified; omitting directory 'docs'`.
3. `mkdir -p lab/{in,out}/{old,new}`
4. The shell. Compare `echo *.txt` (expanded) with `echo "*.txt"` (literal); `ls` never sees the star.
5. `-a` keeps timestamps, permissions, and symbolic links, so differences you see later are real differences, not artifacts of the copy.
