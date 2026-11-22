# 10-tools

Notes on third-party tools. **The tools themselves are not stored in git.** They are other people's code, they are large, and anyone can reinstall them.

## How tools get installed

1. Add the tool to `13-configs/tools.manifest` (name, check command, method, package, purpose).
2. Run `./11-scripts/bootstrap.sh --install`.
3. Run `./11-scripts/lab-doctor.sh` to confirm.

Go tools install into `~/go/bin`. Make sure it is on your `PATH`:

```bash
echo 'export PATH="$HOME/go/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
```

If a Go tool named `httpx` conflicts with a Python package of the same name, put `~/go/bin` first in `PATH` (as above).

## Tools that need a manual install

Use **one** GDB enhancement at a time (pwndbg, GEF, or PEDA). They conflict if all are loaded.

```bash
# pwndbg (recommended for exploit development)
git clone https://github.com/pwndbg/pwndbg ~/tools/pwndbg
cd ~/tools/pwndbg && ./setup.sh

# GEF (single-file alternative)
git clone https://github.com/hugsy/gef ~/tools/gef
echo "source ~/tools/gef/gef.py" >> ~/.gdbinit
```

Keep clones under `~/tools` (which points at `/data/tools`), not inside this repository.

## If you already have clones inside `10-tools/`

They are ignored by git, so nothing is lost, but they take space on the system disk. Move them out and link back:

```bash
mv 10-tools/reverse-engineering/pwndbg ~/tools/pwndbg
ln -s ~/tools/pwndbg 10-tools/reverse-engineering/pwndbg
```

## Per-tool notes

Write one short note per tool you actually use (what it is for, the 5 to 10 commands you need, a safe example). Put each note here as `<tool>.md` using the lesson template, and mention the tool in `01-docs/04-tool-inventory.md`.

## Using tools on real targets

Whether a tool is allowed depends on the target's rules, not on whether it is installed. Check `SCOPE.md` for automation and AI-tool rules before you run anything that sends traffic.
