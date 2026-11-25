---
title: Archives and Compression (tar, gzip, bzip2, xz)
status: draft
level: beginner
time: 75 min
created: 2026-11-25
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-05-links-and-inodes]
tools: [tar, gzip, bzip2, xz]
lab-safe: yes
---

# Part 06: Archives and Compression

> After this lesson you can bundle a directory into one file, compress it, list what is inside without unpacking, and restore it to a chosen place. The RHCSA objective is "archive, compress, unpack, and uncompress files using tar, gzip, and bzip2".

## 1. Concept

Two separate jobs that are usually combined:

- **Archiving** (`tar`): many files and directories become **one** file, keeping names, permissions, owners, and times. No size saving.
- **Compression** (`gzip`, `bzip2`, `xz`): one file becomes a smaller file.

`tar -czf` does both: `c` create, `z` gzip, `f` file name. A `.tar.gz` (or `.tgz`) is a tar archive compressed with gzip.

| Tool | tar flag | Extension | Speed | Size |
|------|----------|-----------|-------|------|
| gzip | `z` | `.gz` | fast | medium |
| bzip2 | `j` | `.bz2` | slower | smaller |
| xz | `J` | `.xz` | slowest | smallest |

## 2. Why it matters

- **Defender's view:** you collect logs and configs into one archive as evidence, and compare checksums later.
- **Attacker's view:** data is archived and compressed before exfiltration. Large unexpected archives in `/tmp` are an indicator worth hunting.
- **Exam view:** backup-and-restore tasks are routine; the wrong target directory is the usual mistake.

## 3. Essential commands

| Command | What it does |
|---------|--------------|
| `tar -czf out.tar.gz DIR` | Create gzip archive |
| `tar -cjf out.tar.bz2 DIR` | Create bzip2 archive |
| `tar -cJf out.tar.xz DIR` | Create xz archive |
| `tar -tf out.tar.gz` | **List** contents (does not extract) |
| `tar -xf out.tar.gz` | Extract (compression is auto-detected) |
| `tar -xf out.tar.gz -C DEST` | Extract into DEST (DEST must exist) |
| `tar -xvf ...` | Verbose: print each name |
| `gzip FILE` / `gunzip FILE.gz` | Compress / decompress one file (replaces it) |
| `bzip2 FILE` / `bunzip2 FILE.bz2` | Same, bzip2 |
| `xz FILE` / `unxz FILE.xz` | Same, xz |
| `gzip -k FILE` | Keep the original |

Flag mnemonic: **c**reate, e**x**tract, lis**t**, **v**erbose, **f**ile (the file name must follow `f` directly), **z/j/J** compression, **C** change directory.

## 4. Demonstration

*Real output from a test run. Sizes and dates will differ.*

**Create and list:**

```text
$ tar -czf backup.tar.gz docs
$ tar -tzf backup.tar.gz
docs/
docs/notes-hard.txt
docs/report-2026.txt
docs/tasks.txt
docs/notes.txt
$ ls -l backup.tar.gz
-rw-r--r-- 1 root root 304 Nov 25 14:04 backup.tar.gz
```

Always list before you extract: it shows where files will land. Your order and size will differ. (Notice `notes.txt` comes last: it is a hard link to `notes-hard.txt`, see below.)

**Extract into a chosen directory:**

```text
$ mkdir restore
$ tar -xzf backup.tar.gz -C restore
$ ls restore/docs
notes-hard.txt  notes.txt  report-2026.txt  tasks.txt
```

**Pitfall: where `-C` goes.** Options after a member name are not applied to it. This extracted into the **current** directory, not `restore`:

```text
$ tar -xzf backup.tar.gz docs/notes.txt -C restore
```

Put `-C DEST` **before** the member names, or right after the archive name as above with no member names.

**Absolute paths are stripped:**

```text
$ tar -czf etc-hosts.tar.gz /etc/hostname
tar: Removing leading `/' from member names
$ tar -tzf etc-hosts.tar.gz
etc/hostname
```

That message is normal and protective: tar will not overwrite `/etc/hostname` when you extract.

**Hard links inside an archive** (from part 05): the second name is stored as a link entry (size 0, type `h`), not a second copy:

```text
$ tar -tvf backup.tar.gz
drwxr-xr-x root/root         0 2026-11-25 14:04 docs/
-rw-r--r-- root/root        37 2026-11-25 14:04 docs/notes-hard.txt
-rw-r--r-- root/root        26 2026-11-25 14:04 docs/report-2026.txt
-rw-r--r-- root/root        33 2026-11-25 14:04 docs/tasks.txt
hrw-r--r-- root/root         0 2026-11-25 14:04 docs/notes.txt link to docs/notes-hard.txt
```

**Compare compressors** on the same data (`seq 1 50000 > numbers.txt`, 288,894 bytes):

```text
raw     288894
gzip    109156
bzip2    68508
xz        9832
```

**Auto-detect, and a trap:**

```text
$ tar -cJf n.tar.xz numbers.txt
$ tar -xzf n.tar.xz
gzip: stdin: not in gzip format
tar: Child returned status 1
$ tar -xf n.tar.xz
```

`-z` forces gzip. Plain `-xf` works for every format, so prefer it when extracting.

**Single files:**

```text
$ gzip -k numbers.txt && ls -l numbers.txt*
-rw-rw-r-- 1 student student 288894 Nov 25 08:07 numbers.txt
-rw-rw-r-- 1 student student 109156 Nov 25 08:07 numbers.txt.gz
$ gunzip numbers.txt.gz
```

Without `-k`, `gzip` deletes the original. If `bzip2` is not found on a minimal Rocky install: `sudo dnf install bzip2`.

## 5. Hands-on practice

Work in `~/rhcsa-lab/m03`.

1. **Task G.** Create `backup.tar.gz` from the `docs` directory.
2. **Task H.** Create `restore`, and unpack the archive into it so `restore/docs/notes.txt` exists.
3. List the archive with `tar -tvf` and read the permissions and owner columns.
4. Make `.bz2` and `.xz` archives of `logs` and compare sizes with `ls -l`.
5. Create `seq 1 50000 > demo/numbers.txt`, compress with each tool using `-k` (or copies), and record the sizes.
6. Extract only `docs/notes.txt` from the archive into `demo` (use `-C demo` before the member).

Check your work: `m03 check 6`

## 6. Verification

- [ ] `m03 check 6` shows two `[ OK ]` lines.
- [ ] I can list an archive before extracting it.
- [ ] I can extract into a specific directory.
- [ ] I can name the flag for gzip, bzip2, and xz.

## 7. Check yourself

1. What is the difference between archiving and compressing?
2. Which command shows an archive's contents without extracting?
3. Why does tar say "Removing leading `/'"?
4. Which compressor gave the smallest result above, and what is the trade-off?
5. `tar -xzf file.tar.xz` fails. What do you run instead?

## 8. Ethics and safety note

Archives can hold sensitive data. Do not leave backups with credentials in shared folders, and never archive and copy data you are not authorized to take. Extracting archives from untrusted sources can write files in unexpected places; always run `tar -tf` first.

## 9. Documentation

Write a one-line "create / list / extract" cheat sheet in `notes/lesson-notes.md`, then:

```bash
git add -A && git commit -m "rhcsa: complete module 03 part 06 (archives and compression)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `tar: Cannot open: No such file or directory` | Typo, or wrong directory | `ls`, check the name |
| `tar: ... Cannot open ... -C` target | Destination directory does not exist | `mkdir` it first |
| `gzip: stdin: not in gzip format` | Wrong flag for the format | Use `tar -xf` |
| Files landed in the wrong place | `-C` after a member name | Put `-C DEST` first |
| `bzip2: command not found` | Minimal install | `sudo dnf install bzip2` |

## Further reading

- `man tar`, `info tar`, `man gzip`

## Answers

1. Archiving combines files into one; compressing shrinks data. tar archives, gzip/bzip2/xz compress.
2. `tar -tf FILE`.
3. It strips the leading slash so extraction cannot overwrite absolute system paths.
4. xz, at the cost of more CPU time and slower speed.
5. `tar -xf file.tar.xz`.
