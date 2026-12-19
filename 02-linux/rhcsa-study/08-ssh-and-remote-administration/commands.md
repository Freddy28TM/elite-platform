# Module 08: SSH and Remote Administration - Commands

Taken from the lessons, which explain each one.

## SSH Keys, File Transfer, and Hardening

| Command | What it does |
|---------|--------------|
| `ssh USER@HOST` | Remote login |
| `ssh-keygen -t ed25519 -C "label"` | Create a key pair |
| `ssh-copy-id USER@HOST` | Install your public key |
| `ssh-add` | Load a key into the agent |
| `scp FILE USER@HOST:PATH` | Copy a file |
| `rsync -av --dry-run SRC/ USER@HOST:DST/` | Preview a sync; drop `--dry-run` to run it |
| `ssh-keygen -lf FILE` | Show a key fingerprint |
| `sudo sshd -t` | Check the server configuration |
| `sudo sshd -T` | Print the effective configuration |

In `rsync`, `SRC/` copies the contents and `SRC` copies the directory itself.
