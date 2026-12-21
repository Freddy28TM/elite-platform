---
title: dnf, RPM, Repositories, and Flatpak
status: draft
level: beginner
time: 75 min
created: 2026-12-19
prerequisites: [02-linux/rhcsa-study/05-processes-and-services/lessons/part-02-services-targets-and-boot-recovery]
tools: [dnf, rpm, flatpak]
lab-safe: yes
---

# Part 01: dnf, RPM, Repositories, and Flatpak

> After this lesson you can install, update, and remove software, add a repository by hand, undo a transaction, and manage Flatpak applications.

## 1. Concept

An **RPM** is a package. A **repository** is a catalogue of packages. **dnf** is the librarian: it finds the package, fetches whatever it depends on, and records the transaction. `rpm` handles single packages and queries.

**Flatpak** delivers desktop applications with their own runtimes from a **remote**, separately from system packages.

RHEL 10 ships its software as ordinary RPMs, not module streams. Expect `dnf module` mainly on RHEL 8 and 9, and check the live exam objectives.

## 2. Why it matters

- **Defender's view:** patching is one of the most effective controls, and signatures prove who built a package.
- **Attacker's view:** an untrusted repository runs its install scripts as root.

## 3. Essential commands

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

## 4. Demonstration

A repository file, `/etc/yum.repos.d/lab.repo`. This one uses a local directory, so it works offline:

```ini
[lab]
name=Lab local repository
baseurl=file:///srv/repo
enabled=1
gpgcheck=0
```

`gpgcheck=0` is acceptable only for this local exercise. For any real repository use `gpgcheck=1` with a `gpgkey=` line.

```bash
sudo dnf install -y createrepo_c dnf-plugins-core
sudo mkdir -p /srv/repo
sudo dnf download --destdir /srv/repo tree
sudo createrepo_c /srv/repo
sudo dnf clean all
dnf repolist
sudo dnf --disablerepo='*' --enablerepo=lab install -y tree
```

Flatpak:

```bash
sudo dnf install -y flatpak
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remotes
flatpak search calculator
```

## 5. Hands-on practice

1. Build the `lab` repository and install `tree` from it.
2. Find the package that provides `semanage`, then install it.
3. Undo the `tree` installation with `dnf history undo`.
4. Run `rpm -qf /etc/ssh/sshd_config` and `rpm -V openssh-server`.
5. Add the Flathub remote, list it, then remove it with `flatpak remote-delete`.

## 6. Verification

- [ ] `dnf repolist` shows `lab`.
- [ ] `dnf history` shows the undo transaction.
- [ ] I can find a file's package in both directions.

## 7. Check yourself

1. What is the difference between `dnf provides` and `rpm -qf`?
2. What does `gpgcheck=1` protect against?
3. In `rpm -V` output, what does `5` mean?

## 8. Ethics and safety note

Add only repositories you trust. Remove the unsigned lab repository when you finish.

## 9. Documentation

Commit with `rhcsa: complete module 06 (software management)`.

## Troubleshooting

| Problem | Likely cause | Fix |
|---------|--------------|-----|
| `Failed to download metadata` | Wrong `baseurl`, or no DNS | Test the URL with `curl -I` |
| New packages are not visible | Old metadata | Re-run `createrepo_c`, then `dnf clean all` |
| `GPG check FAILED` | Key missing or wrong | Import the vendor's key after verifying its fingerprint |

## Further reading

- `man dnf`, `man 5 dnf.conf`, `man flatpak`

## Answers

1. `dnf provides` searches repositories and installed packages; `rpm -qf` covers installed files only.
2. Packages altered or built by someone without the trusted key.
3. The file's digest differs from the packaged one. This is normal for edited config files and suspicious for binaries.
