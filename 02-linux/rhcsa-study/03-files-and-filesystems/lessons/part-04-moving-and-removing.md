---
title: Moving, Renaming, and Removing
status: draft
level: beginner
time: 60 min
created: 2026-11-25
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-03-creating-and-copying]
tools: [mv, rm, rmdir]
lab-safe: yes
---

# Part 04: Moving, Renaming, and Removing

> After this lesson you can rename and move files, delete files and directories on purpose, and use a short routine that stops you deleting the wrong thing. There is no recycle bin on the command line.

## 1. Concept

- `mv` does two jobs with one command: it **renames** (same directory) and it **moves** (different directory). Inside one filesystem it only changes the name, so it is instant even for huge files.
- `rm` removes **names**. For an ordinary file with no other links, that frees the data. There is **no undo** and no trash folder.
- `rmdir` removes only **empty** directories. `rm -r` removes a directory and everything inside it.

## 2. Why it matters

- **Defender's view:** accidental deletion destroys logs and evidence. Attackers deliberately delete logs to hide; knowing what removal looks like helps you spot it (module 13).
- **Attacker's view:** removing tools and artifacts after use is basic hygiene. Defenders look for the gaps.
- **Exam view:** a mistyped `rm` can wipe your work for the rest of the exam. The safe routine below costs five seconds.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `mv OLD NEW` | Rename (or overwrite `NEW` if it exists) |
| `mv FILE DIR/` | Move a file into a directory |
| `mv -v`, `mv -i` | Verbose; ask before overwriting |
| `rm FILE` | Remove a file |
| `rm -i FILE` | Ask before each removal |
| `rm -v` | Say what was removed |
| `rm -r DIR` | Remove a directory and its contents |
| `rm -f FILE` | Force: no questions, no error if missing |
| `rmdir DIR` | Remove an empty directory |
| `rm -- -name` | Remove a file whose name starts with `-` |

## 4. Demonstration

*Real output from a test run. Your names and dates will differ.*

**Rename and move:**

```text
$ ls docs
notes.txt  report-2026.txt  todo.txt
$ mv docs/todo.txt docs/tasks.txt
$ ls docs
notes.txt  report-2026.txt  tasks.txt
$ mv -v demo/notes-copy.txt demo/notes-renamed.txt
renamed 'demo/notes-copy.txt' -> 'demo/notes-renamed.txt'
$ mv demo/notes.txt projects/alpha/docs/
$ ls projects/alpha/docs
notes.txt
```

Same command, two meanings: the first line renamed, the last one moved into a directory.

**The safe-delete routine: preview, then delete, then verify.**

```text
$ echo rm logs/*.1
rm logs/app.log.1
$ rm -v logs/app.log.1
removed 'logs/app.log.1'
$ ls logs
app.log
```

`echo` in front shows exactly what the shell would run after wildcard expansion. If the list is wrong, you have lost nothing.

**Files, directories, and the difference between `rm` and `rmdir`:**

```text
$ rm demo/a
rm: cannot remove 'demo/a': Is a directory
$ rmdir demo/a
rmdir: failed to remove 'demo/a': Directory not empty
$ rmdir demo/a/b && rmdir demo/a
$ rm -rv demo/x
removed directory 'demo/x/q'
removed directory 'demo/x/p'
removed directory 'demo/x'
```

**`rm` without and with `-f` on a missing file:**

```text
$ rm nonexistent.txt; echo "exit status: $?"
rm: cannot remove 'nonexistent.txt': No such file or directory
exit status: 1
$ rm -f nonexistent.txt; echo "exit status: $?"
exit status: 0
```

`-f` hides the error, which makes real mistakes invisible. Do not add it out of habit.

**The classic accident: an empty variable.**

```text
$ V=; echo rm -rf "$V"/*
rm -rf /bin /boot /dev /etc /home /lib /lib64 /opt /proc /root /run /sbin /usr /var ...
```

*(Output shortened. Only `echo` ran; nothing was deleted.)* An unset variable turned `"$V"/*` into `/*`. GNU `rm` refuses `rm -rf /` itself ("it is dangerous to operate recursively on '/'"), but it does **not** protect `/*`. In scripts, make the shell stop instead:

```text
$ V=; echo "${V:?V is not set}"
bash: V: V is not set
```

`${V:?message}` aborts if `V` is empty or unset.

**Names that start with a dash:**

```text
$ touch ./-odd.txt; rm -- -odd.txt
```

`--` means "no more options"; everything after it is a file name.

On RHEL-family systems the **root** account's shell usually defines `rm`, `cp`, and `mv` as aliases with `-i`, so root is asked before every overwrite or removal. Run `alias` to see yours. Aliases do not apply inside scripts.

## 5. Hands-on practice

Work in `~/rhcsa-lab/m03`.

1. **Task C.** Rename `docs/todo.txt` to `docs/tasks.txt`.
2. **Task D.** Remove `logs/app.log.1`, but keep `logs/app.log`. Use the preview routine: `echo rm ...`, then the real command, then `ls logs`.
3. In `demo`, create `d1/e/f` with `mkdir -p`. Try `rmdir demo/d1`, then `rmdir demo/d1/e/f demo/d1/e demo/d1`. Explain each result.
4. Create `demo/big` with ten empty files (`touch demo/big/file{1..10}`), then remove only the even-numbered ones. Preview first.
5. Run `alias` and note whether `rm`, `cp`, or `mv` are aliased on your system.

Check your work: `m03 check 4`

## 6. Verification

- [ ] `m03 check 4` shows two `[ OK ]` lines.
- [ ] I used `echo` to preview a wildcard before I used `rm`.
- [ ] I can explain why `rm -f` can hide mistakes.
- [ ] I can say when `mv` renames and when it moves.

## 7. Check yourself

1. What does `mv a.txt b.txt` do if `b.txt` already exists and you gave no flags?
2. Why does `rm somedir` fail, and what are two ways to remove it?
3. What does `${DIR:?}` protect you from in `rm -rf "${DIR:?}"/*`?
4. Is there a way to recover a file after `rm`? What should you do instead before risky deletions?
5. How do you remove a file named `-rf`?

## 8. Ethics and safety note

Deleting logs or files on a system you do not own, to hide what you did, is both a crime and the opposite of what this course teaches. In the lab, delete only inside `~/rhcsa-lab`. Never run a recursive `rm` with a wildcard or variable you have not previewed.

## 9. Documentation

Write down the preview-then-delete routine in your own words in `notes/lesson-notes.md`, then:

```bash
git add -A && git commit -m "rhcsa: complete module 03 part 04 (moving and removing)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `rm: cannot remove ...: Is a directory` | `rm` needs `-r` for directories | Use `rm -r`, or `rmdir` if it should be empty |
| `rmdir: Directory not empty` | Something is still inside | `ls -la` it; hidden files count |
| `mv: cannot move ... to a subdirectory of itself` | Target is inside the source | Pick a target outside the source |
| Prompted `remove regular file?` every time | Alias with `-i` | Normal; answer `y`, or use `\rm` once on purpose |

## Further reading

- `man mv`, `man rm`
- `info coreutils 'rm invocation'`

## Answers

1. It silently overwrites `b.txt`. Use `mv -i` (ask) or `mv --update=none` (never overwrite) when unsure.
2. `rm` removes files, not directories. Use `rm -r somedir`, or empty it and use `rmdir somedir`.
3. It stops the command if `DIR` is empty or unset, so the glob cannot turn into `/*`.
4. No, not with normal tools. Copy first (`cp -a`) or snapshot the VM before risky changes.
5. `rm -- -rf` (or `rm ./-rf`).
