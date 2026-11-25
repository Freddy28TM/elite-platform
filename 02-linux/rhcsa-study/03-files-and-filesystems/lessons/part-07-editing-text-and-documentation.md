---
title: Editing Text and Finding Documentation
status: draft
level: beginner
time: 75 min
created: 2026-11-25
prerequisites: [02-linux/rhcsa-study/03-files-and-filesystems/lessons/part-06-archives-and-compression]
tools: [vim, nano, man, info, help]
lab-safe: yes
---

# Part 07: Editing Text and Finding Documentation

> After this lesson you can edit a file in vim without getting trapped, and find the answer to "how does this command work?" using only what is installed on the machine. On the exam you have no internet, so this is a core skill.

## 1. Concept

**Editing.** On servers there is no mouse and no graphical editor. `vi`/`vim` is on nearly every Linux system, so you must be able to use it. `nano` is simpler and fine too, if installed. Vim has **modes**:

| Mode | How to enter | What keys do |
|------|--------------|--------------|
| Normal | `Esc` | Keys are commands (move, delete, copy) |
| Insert | `i`, `a`, `o` from Normal | Keys type text |
| Command-line | `:` from Normal | Save, quit, search/replace |

If you are lost, press `Esc` twice. You are back in Normal mode.

**Documentation** lives on the machine:

- `man COMMAND`: the manual page. Sections: 1 commands, 5 file formats, 8 admin commands.
- `info COMMAND`: longer GNU manuals.
- `COMMAND --help` and the shell builtin `help CMD`: short summaries.
- `/usr/share/doc/`: package documentation and examples.
- `man -k WORD` (or `apropos WORD`): search manual page titles.

## 2. Why it matters

- **Defender's view:** config changes are edits. A careful editor habit (backup first, then edit, then verify) prevents outages.
- **Attacker's view:** on a minimal box, vi is often the only editor; reading `man` pages locally leaves no network trace.
- **Exam view:** you will edit config files and must look up unfamiliar options offline.

## 3. Essential commands

**Vim keys** (Normal mode unless stated):

| Keys | Action |
|------|--------|
| `i` / `a` / `o` | Insert before cursor / after cursor / new line below |
| `Esc` | Back to Normal mode |
| `h j k l` or arrows | Move |
| `gg` / `G` / `5G` | Top / bottom / line 5 |
| `0` / `$` | Start / end of line |
| `x` | Delete a character |
| `dd` / `yy` / `p` | Delete line / copy line / paste |
| `cc` | Replace the whole line (enters Insert mode) |
| `u` / `Ctrl-r` | Undo / redo |
| `/word` then `n` | Search, next match |
| `:w` / `:q` / `:wq` | Save / quit / save and quit |
| `:q!` | Quit and discard changes |
| `:%s/old/new/g` | Replace everywhere |
| `:set number` | Show line numbers |

Learn the editor: run `vimtutor` (about 30 minutes, worth it).

**Documentation:**

| Command | What it does |
|---------|--------------|
| `man ls` | Open the manual (`q` quits, `/word` searches, `n` next) |
| `man 5 passwd` | A specific section (the file format, not the command) |
| `man -k "copy file"` | Search by keyword |
| `info coreutils` | Longer GNU manual |
| `ls --help` | Short usage |
| `help cd` | Help for a shell builtin |
| `type cd` | Is it a builtin, alias, or program? |
| `ls /usr/share/doc` | Package docs |

## 4. Demonstration

*Real output from a test run for the shell help commands. Manual pages are not shown here because they are long and depend on what is installed.*

```text
$ type cd
cd is a shell builtin
$ type ls
ls is hashed (/usr/bin/ls)
$ help cd | head -3
cd: cd [-L|[-P [-e]] [-@]] [dir]
    Change the shell working directory.
```

`type ls` may instead say `ls is aliased to ...` on your system, which is also normal. `cd` has no man page of its own because it is a shell builtin: use `help cd`.

**Editing walkthrough: change `Status: draft` to `Status: reviewed`.**

```text
$ vim docs/report-2026.txt
```

1. The file opens in Normal mode. Type `2G` to jump to line 2.
2. Type `cc`. The line is cleared and you are in Insert mode.
3. Type `Status: reviewed`.
4. Press `Esc`.
5. Type `:wq` and press Enter.

Check: `cat docs/report-2026.txt` should show:

```text
Report 2026
Status: reviewed
```

**Missing tools on a minimal system.** On RHEL-family systems `vi` is the minimal build; install the full one with `sudo dnf install vim-enhanced` to get `vimtutor` and syntax colours. If a command is missing, find the package with `dnf provides '*/vimtutor'`. If `man -k` finds nothing, build the index: `sudo mandb`. If `man` itself is missing: `sudo dnf install man-db`.

## 5. Hands-on practice

Work in `~/rhcsa-lab/m03`.

1. **Task I.** Edit `docs/report-2026.txt` with vim so line 2 reads exactly `Status: reviewed`.
2. Run `vimtutor` and finish lessons 1 and 2.
3. In `demo`, create a file with vim that contains five lines. Then: delete line 3 (`dd`), copy line 1 and paste it at the end (`yy`, `G`, `p`), undo (`u`), and quit without saving (`:q!`).
4. Use `:%s/e/E/g` on a copy of a file and then undo it.
5. Without searching the internet, find which man page section describes `/etc/passwd`, and name two fields in it.
6. Use `man -k` to find a command that can compare two files. Write down its name.
7. Open `/usr/share/doc` and find one package that ships example files.

Check your work: `m03 check 7`

## 6. Verification

- [ ] `m03 check 7` shows `[ OK ]`.
- [ ] I can enter and leave Insert mode and save and quit without help.
- [ ] I can use `man`, `info`, `--help`, and `help` and say when to pick each.
- [ ] I know that `:q!` discards changes.

## 7. Check yourself

1. You press `i`, type text, and nothing else works as a command. Why?
2. How do you quit vim and throw away your edits?
3. Which command shows the manual for the file format of `/etc/passwd`?
4. Why does `man cd` not help, and what do you use?
5. What is `/usr/share/doc` for?

## 8. Ethics and safety note

Editing system files carelessly can lock you out. Before editing a real config, copy it (`cp -a file file.bak`), and use the editor's own checkers where they exist (for example `visudo` for sudoers). Never edit files on systems you are not authorized to change.

## 9. Documentation

Add your vim key cheat sheet, in your own words, to `notes/lesson-notes.md`, then:

```bash
git add -A && git commit -m "rhcsa: complete module 03 part 07 (editing and documentation)"
```

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| Cannot type text | In Normal mode | Press `i` |
| Keys act strangely | Left in Insert or command mode | `Esc` twice |
| `E37: No write since last change` | Quit with unsaved edits | `:wq` or `:q!` |
| `E212: Can't open file for writing` | No permission | Quit `:q!`, reopen with `sudo` |
| Swap file warning | An earlier session crashed or another is open | Recover or delete the `.swp` file only if you are sure |
| `man: command not found` | Not installed | `sudo dnf install man-db` |

## Further reading

- `vimtutor`, `:help` inside vim
- `man man`

## Answers

1. You are in Insert mode; press `Esc` to return to Normal mode.
2. `:q!`
3. `man 5 passwd`
4. `cd` is a shell builtin. Use `help cd`.
5. Documentation and example files shipped by installed packages.
