# Module 18: Security Application - Commands

Taken from the lessons, which explain each one.

## Applying It - Hardening and Baselines

| Command | What it does |
|---------|--------------|
| `dnf updateinfo list security` | Outstanding security updates, where the repository publishes them |
| `ss -tulnp` | Listening services |
| `systemctl list-unit-files --state=enabled` | What starts at boot |
| `awk -F: '$3==0' /etc/passwd` | Accounts with UID 0 |
| `rpm -Va` | Files that differ from their packages |
| `systemd-analyze security UNIT` | Sandbox rating of a service |
| `auditctl -l` / `augenrules --load` | List / load audit rules |
| `oscap xccdf eval ...` | Scan against a security profile |
