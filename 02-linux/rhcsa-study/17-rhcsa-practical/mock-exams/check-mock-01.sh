#!/usr/bin/env bash
# check-mock-01.sh - mark Mock Exam 01. Run on the practice VM after a reboot.
# It only reads system state, except for one temporary directory that it removes.
# usage: sudo ./check-mock-01.sh [--help]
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

sh_check "01 hostname"               '[[ $(hostnamectl --static) == exam.lab.local ]]'
sh_check "02 group and users"        '[[ $(getent group analysts | cut -d: -f3) == 6000 && $(id -u maya) == 3001 && $(id -u omar) == 3002 ]] && id -nG maya | grep -qw analysts && id -nG omar | grep -qw analysts'
sh_check "02 batch cannot log in"    'getent passwd batch | grep -Eq "(nologin|false)$"'
sh_check "03 password age"           '[[ $(getent shadow maya | cut -d: -f5) == 45 ]]'
sh_check "04 sudo for analysts"      'visudo -c && sudo -l -U maya | grep -Eq "\) (NOPASSWD: )?ALL"'
sh_check "05 shared directory"       '[[ $(stat -c "%a %G" /srv/analysts) == "2770 analysts" ]]'
sh_check "06 ACL for omar"           'getfacl -cp /srv/report.txt | grep -q "^user:omar:r--" && [[ $(stat -c %U /srv/report.txt) == root ]]'
sh_check "07 XFS mounted"            '[[ $(findmnt -no FSTYPE /mnt/exam) == xfs ]]'
sh_check "07 fstab uses UUID"        'grep -Eq "^UUID=[^ 	]+[ 	]+/mnt/exam[ 	]" /etc/fstab'
sh_check "08 extent size"            '[[ $(vgs --noheadings --nosuffix --units m -o vg_extent_size vgexam | tr -d " ") == 16.00 ]]'
sh_check "08 volume is 640 MiB"      '[[ $(lvs --noheadings --nosuffix --units m -o lv_size vgexam/lvexam | tr -d " ") == 640.00 ]]'
sh_check "08 ext4 mounted"           '[[ $(findmnt -no FSTYPE /mnt/lvexam) == ext4 ]]'
sh_check "09 256 MiB swap active"    'swapon --show=SIZE --bytes --noheadings | awk "\$1>=250*1048576 && \$1<=260*1048576{f=1} END{exit !f}"'
sh_check "10 page on 8282"           'curl -fs --max-time 5 http://localhost:8282/ | grep -q "exam ready"'
sh_check "10 httpd enabled"          'systemctl is-enabled httpd'
sh_check "10 firewall open"          'firewall-cmd --permanent --list-ports | grep -qw 8282/tcp && firewall-cmd --list-ports | grep -qw 8282/tcp'
sh_check "10 SELinux enforcing"      '[[ $(getenforce) == Enforcing ]] && grep -q "^SELINUX=enforcing" /etc/selinux/config'
sh_check "11 cron job"               'crontab -u maya -l | grep -Eq "^(\*/15|0,15,30,45) \* \* \* \* .*logger -t exam heartbeat"'
sh_check "12 persistent journal"     'ls -d /var/log/journal/*/'
sh_check "13 chrony"                 'grep -Eq "^(server|pool) pool\.ntp\.org" /etc/chrony.conf && systemctl is-active chronyd && systemctl is-enabled chronyd'

tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
touch "$tmp/a" "$tmp/b c"; mkdir "$tmp/sub"; touch "$tmp/sub/d"
check_count() { [[ $(/usr/local/bin/count.sh "$tmp" | tr -dc 0-9) == 2 ]] || return 1
                /usr/local/bin/count.sh; [[ $? -eq 2 ]]; }
check "14 count.sh" check_count
sh_check "15 list of large files"    '[[ -s /root/bigfiles.txt ]] && diff <(find /etc -type f -size +100k | sort) <(sort /root/bigfiles.txt)'
sh_check "16 bzip2 archive"          'tar -tjf /root/etc.tar.bz2 | grep -q "etc/ssh/sshd_config"'

total=$((PASS + FAIL))
printf '\nScore: %d of %d checks (%d%%)\n' "$PASS" "$total" $((PASS * 100 / total))
[[ $FAIL -eq 0 ]]
