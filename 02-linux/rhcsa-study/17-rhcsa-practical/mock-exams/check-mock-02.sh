#!/usr/bin/env bash
# check-mock-02.sh - mark Mock Exam 02. Run on the practice VM after a reboot.
# It only reads system state, except for one temporary directory that it removes.
# usage: sudo ./check-mock-02.sh [--help]
set -uo pipefail

case "${1:-}" in -h|--help) sed -n '2,4p' "$0" | sed 's/^# //'; exit 0 ;; esac
[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 2; }

PASS=0; FAIL=0
check() { # check "description" command...
  local text="$1"; shift
  if "$@" &>/dev/null; then printf '  [ OK ] %s\n' "$text"; PASS=$((PASS + 1))
  else printf '  [FAIL] %s\n' "$text"; FAIL=$((FAIL + 1)); fi
}
sh_check() { local text="$1"; shift; check "$text" bash -c "$1"; }

sh_check "01 hostname"               '[[ $(hostnamectl --static) == server2.exam.lab ]]'
sh_check "02 group and users"        '[[ $(getent group devs | cut -d: -f3) == 5500 && $(id -u lena) == 4101 && $(id -u raj) == 4102 ]] && id -nG lena | grep -qw devs && id -nG raj | grep -qw devs'
sh_check "02 svc cannot log in"      'getent passwd svc | grep -Eq "(nologin|false)$"'
sh_check "03 password age"           '[[ $(getent shadow raj | cut -d: -f5) == 30 ]]'
sh_check "04 sudo for devs"          'visudo -c && sudo -l -U lena | grep -Eq "\) (NOPASSWD: )?ALL"'
sh_check "05 shared directory"       '[[ $(stat -c "%a %G" /srv/devs) == "2770 devs" ]]'
sh_check "06 ACL for lena"           'getfacl -cp /srv/data.txt | grep -q "^user:lena:rw-" && [[ $(stat -c %U /srv/data.txt) == root ]]'
sh_check "07 XFS mounted"            '[[ $(findmnt -no FSTYPE /mnt/data) == xfs ]]'
sh_check "07 fstab uses UUID"        'grep -Eq "^UUID=[^ 	]+[ 	]+/mnt/data[ 	]" /etc/fstab'
sh_check "08 extent size"            '[[ $(vgs --noheadings --nosuffix --units m -o vg_extent_size vgdata | tr -d " ") == 8.00 ]]'
sh_check "08 volume is 400 MiB"      '[[ $(lvs --noheadings --nosuffix --units m -o lv_size vgdata/lvdata | tr -d " ") == 400.00 ]]'
sh_check "08 ext4 mounted"           '[[ $(findmnt -no FSTYPE /mnt/lvdata) == ext4 ]]'
sh_check "09 128 MiB swap active"    'swapon --show=SIZE --bytes --noheadings | awk "\$1>=124*1048576 && \$1<=132*1048576{f=1} END{exit !f}"'
sh_check "10 page on 8400"           'curl -fs --max-time 5 http://localhost:8400/ | grep -q "service up"'
sh_check "10 httpd enabled"          'systemctl is-enabled httpd'
sh_check "10 firewall open"          'firewall-cmd --permanent --list-ports | grep -qw 8400/tcp && firewall-cmd --list-ports | grep -qw 8400/tcp'
sh_check "10 SELinux enforcing"      '[[ $(getenforce) == Enforcing ]] && grep -q "^SELINUX=enforcing" /etc/selinux/config'
sh_check "11 cron job"               'crontab -u raj -l | grep -Eq "^30 14 \* \* \* .*logger -t beat alive"'
sh_check "12 persistent journal"     'ls -d /var/log/journal/*/'
sh_check "13 chrony"                 'grep -Eq "^(server|pool) time\.google\.com" /etc/chrony.conf && systemctl is-active chronyd && systemctl is-enabled chronyd'

tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
touch "$tmp/a" "$tmp/b c"; mkdir "$tmp/sub"; touch "$tmp/sub/d"
check_dirs() { [[ $(/usr/local/bin/dirs.sh "$tmp" | tr -dc 0-9) == 1 ]] || return 1
               /usr/local/bin/dirs.sh; [[ $? -eq 3 ]]; }
check "14 dirs.sh" check_dirs
sh_check "15 list of .conf files"    '[[ -s /root/confs.txt ]] && diff <(find /etc -type f -name "*.conf" | sort) <(sort /root/confs.txt)'
sh_check "16 gzip archive"           'tar -tzf /root/repos.tar.gz | grep -q "etc/yum.repos.d"'

total=$((PASS + FAIL))
printf '\nScore: %d of %d checks (%d%%)\n' "$PASS" "$total" $((PASS * 100 / total))
[[ $FAIL -eq 0 ]]
