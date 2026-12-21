# Module 06: Software Management - Commands

Taken from the lessons, which explain each one.

## dnf, RPM, Repositories, and Flatpak

| Command | What it does |
|---------|--------------|
| `dnf search WORD` / `info PKG` | Find / describe |
| `dnf install PKG` / `remove PKG` | Install / remove |
| `dnf upgrade` | Update everything |
| `dnf provides '*/semanage'` | Which package supplies a file |
| `dnf repolist` | Enabled repositories |
| `dnf history` / `history undo ID` | Review / reverse a transaction |
| `rpm -qa` / `-ql PKG` / `-qc PKG` | All packages / its files / its config files |
| `rpm -qf FILE` | Which package owns a file |
| `rpm -V PKG` | Compare installed files with the package |
| `flatpak remote-add --if-not-exists NAME URL` | Add a Flatpak remote |
| `flatpak install REMOTE APP` / `list` / `update` / `uninstall` | Manage applications |
