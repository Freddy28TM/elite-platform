# RHCSA Command Quick-Reference (EX200, RHEL 10)

> The essential commands across all 18 modules, on one page, for exam cram and
> lab lookup. Learn these cold; everything else is `man`. This is a reference,
> not a lesson — each module teaches the *why*. **Make every change persistent**
> (`enable`, `--permanent`, `/etc/fstab`, `setsebool -P`) or it fails after the
> mandatory reboot.

Verify the live objectives at redhat.com before booking; see
`00-orientation/exam-objective-map.md`.

---

## 01–02 Tools, shell, text (modules 01, 02)

```bash
man -k keyword ; man 5 passwd      # find/read docs (section 5 = file formats)
grep -E 'pat' f ; grep -r pat dir  # search; -i ignore case, -v invert
cmd > f 2>&1 ; cmd | tee f         # redirect stdout+stderr; pipe and save
find /etc -type f -name '*.conf' -size +100k -mtime -7
sort f | uniq -c | sort -rn        # count and rank
```

## 03 Files, links, archives (module 03)

```bash
cp -a src dst ; mv a b ; rm -rf dir
ln -s target link ; ln target hard # soft vs hard link
tar czf a.tar.gz dir  ; tar xzf a.tar.gz   # gzip
tar cjf a.tar.bz2 dir ; tar xjf a.tar.bz2  # bzip2
tar cJf a.tar.xz dir                        # xz
```

## 04 Users, groups, permissions (module 04)

```bash
useradd -u 3001 -G grp -s /sbin/nologin name ; passwd name
usermod -aG grp name ; usermod -L name       # add to group; lock
groupadd -g 6000 grp ; chage -M 45 name      # max password age
chmod 2770 dir ; chgrp grp dir               # setgid shared dir
setfacl -m u:name:r /path ; getfacl /path    # ACLs
umask 027
```

## 05 Processes and services (module 05)

```bash
systemctl status|start|stop|restart|enable --now UNIT
systemctl get-default ; systemctl set-default multi-user.target
systemctl isolate multi-user.target ; systemctl --failed
ps aux ; top ; kill -9 PID ; renice -n 5 -p PID
tuned-adm active ; tuned-adm profile throughput-performance
```

## 06 Software (module 06)

```bash
dnf install|remove|update PKG ; dnf search TERM ; dnf provides /path/to/file
dnf repolist ; dnf config-manager --add-repo URL
dnf module list ; dnf group install "Group Name"
flatpak remote-add --if-not-exists flathub URL ; flatpak install app
```

## 07 Networking (module 07)

```bash
nmcli con show ; nmcli dev status
nmcli con mod NAME ipv4.addresses 192.168.1.10/24 ipv4.gateway 192.168.1.1 \
  ipv4.dns 192.168.1.1 ipv4.method manual
nmcli con up NAME ; hostnamectl set-hostname host.example.com
ip a ; ip r ; ping -c2 host ; cat /etc/resolv.conf
```

## 08 SSH (module 08)

```bash
ssh-keygen -t ed25519 ; ssh-copy-id user@host
ssh user@host ; scp f user@host:/path
# harden /etc/ssh/sshd_config: PermitRootLogin no ; PasswordAuthentication no
systemctl reload sshd
```

## 09–10 Storage, LVM, swap (modules 09, 10)

```bash
lsblk ; blkid ; parted /dev/vdb mklabel gpt
# partition -> fs -> persistent mount:
mkfs.xfs /dev/vdb1 ; mkfs.ext4 /dev/vdb2
blkid /dev/vdb1                             # get UUID for fstab
echo 'UUID=... /mnt/data xfs defaults 0 0' >> /etc/fstab
systemctl daemon-reload ; mount -a ; findmnt --verify
# LVM
pvcreate /dev/vdc ; vgcreate -s 16M vgx /dev/vdc
lvcreate -l 40 -n lvx vgx ; lvextend -r -L +500M /dev/vgx/lvx
# swap
mkswap /dev/vdb3 ; swapon /dev/vdb3 ; echo 'UUID=... none swap sw 0 0' >> /etc/fstab
```

## 11 Firewall (module 11)

```bash
firewall-cmd --get-active-zones ; firewall-cmd --list-all
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-port=8282/tcp
firewall-cmd --reload ; firewall-cmd --list-ports
```

## 12 SELinux (module 12)

```bash
getenforce ; setenforce 1 ; grep SELINUX= /etc/selinux/config   # keep enforcing
ls -Z /path ; ps -Z
restorecon -Rv /path ; semanage fcontext -a -t httpd_sys_content_t '/web(/.*)?'
setsebool -P httpd_can_network_connect on   # -P = persistent
semanage port -a -t http_port_t -p tcp 8282 ; ausearch -m avc -ts recent ; sealert
```

## 13 Logs and troubleshooting (module 13)

```bash
journalctl -u UNIT ; journalctl -p err -b ; journalctl --since "10 min ago"
mkdir -p /var/log/journal ; systemctl restart systemd-journald   # persistent journal
# boot recovery: at grub, add `rd.break` (early) or `systemd.debug-shell`; reset root pw via rd.break
systemctl --failed ; dmesg | tail
```

## 14 Scheduled tasks and time (module 14)

```bash
crontab -e -u user ; crontab -l -u user      # 'm h dom mon dow cmd'
# e.g. every 15 min:  */15 * * * * logger -t tag msg
systemctl list-timers ; at now +5 minutes
timedatectl ; chronyc sources ; grep -E '^(server|pool)' /etc/chrony.conf
```

## 15 Containers (module 15)

```bash
podman search image ; podman pull image ; podman images
podman run -d --name web -p 8080:80 image ; podman ps ; podman logs web
podman generate systemd --new --name web > ~/.config/systemd/user/web.service
loginctl enable-linger $USER ; systemctl --user enable --now web.service
```

## 16 Bash automation (module 16)

```bash
#!/usr/bin/env bash
set -euo pipefail                       # safe defaults
[[ $# -ge 1 ]] || { echo "usage: $0 DIR" >&2; exit 2; }
dir=$1
count=$(find "$dir" -maxdepth 1 -type f | wc -l)   # regular files directly inside
echo "$count"
```

## 18 Security application (module 18)

```bash
# baseline + harden: combine firewalld (11), SELinux (12), SSH keys (08),
# least-privilege sudo (04), and auditd. Verify with:
ss -tulpn ; systemctl --failed ; getenforce ; firewall-cmd --list-all
```

---

## Exam reflexes (memorize)

1. **Persistence:** `enable --now`, `--permanent` + `--reload`, `/etc/fstab`, `setsebool -P`.
2. **Before any reboot:** `findmnt --verify` and `mount -a` — a bad `fstab` line breaks boot.
3. **SELinux stays enforcing; firewalld stays running.** Don't disable them to "fix" a task — fix the context/port instead (12, 11).
4. **Reboot and re-verify** every task; work that doesn't survive a reboot scores zero.
5. Stuck 10 minutes? Note it, move on, come back.

See the timed practice in `17-rhcsa-practical/` (two mock exams + checkers).
