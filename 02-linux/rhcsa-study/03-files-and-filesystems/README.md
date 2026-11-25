# Module 03: Files and Filesystems

> Create, copy, move, remove, link, archive, and edit files with confidence, and find documentation offline.

**Time:** about 8 hours  **Level:** beginner  **Where:** Parrot or any Linux (a Rocky VM is also fine)

## Lessons (do them in order)

| # | Lesson | Practice checker |
|---|--------|------------------|
| 01 | [The filesystem hierarchy](lessons/part-01-fhs.md) | none |
| 02 | [Navigation, paths, reading `ls`](lessons/part-02-navigation-and-paths.md) | `m03 setup` |
| 03 | [Creating and copying](lessons/part-03-creating-and-copying.md) | `m03 check 3` |
| 04 | [Moving and removing](lessons/part-04-moving-and-removing.md) | `m03 check 4` |
| 05 | [Hard and symbolic links](lessons/part-05-links-and-inodes.md) | `m03 check 5` |
| 06 | [Archives and compression](lessons/part-06-archives-and-compression.md) | `m03 check 6` |
| 07 | [Editing text and documentation](lessons/part-07-editing-text-and-documentation.md) | `m03 check 7` |
| 08 | [Final review and timed tasks](lessons/part-08-final-review.md) | `m03 check` |

## How the practice works

`commands/files-lab.sh` builds a small practice folder at `~/rhcsa-lab/m03` and checks your work. It never touches anything outside that folder.

```bash
cd ~/cybersecurity/elite-platform/02-linux/rhcsa-study/03-files-and-filesystems
./commands/files-lab.sh setup      # create the practice files
./commands/files-lab.sh check      # see what you have done so far
./commands/files-lab.sh reset      # start over (asks first)
```

Lesson 02 shows how to set the short alias `m03`.

## Objectives

By the end you can:

- [ ] Explain the main directories of the filesystem hierarchy
- [ ] Move around with absolute and relative paths and read `ls -l`
- [ ] Create nested directories and copy trees correctly
- [ ] Rename, move, and delete safely
- [ ] Explain and create hard and symbolic links
- [ ] Create, list, and extract tar archives with gzip, bzip2, or xz
- [ ] Edit files in vim and find answers with man, info, and /usr/share/doc

## Notes and commands

- Your own notes go in `notes/lesson-notes.md`.
- `commands.md` is the quick command list.

## Status

Update `00-progress/` when you finish. This module is complete when `m03 check` is all green and you can do the timed tasks in part 08 in 15 minutes.
