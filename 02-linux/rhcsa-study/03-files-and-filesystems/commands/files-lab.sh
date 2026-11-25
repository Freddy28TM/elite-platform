#!/usr/bin/env bash
# files-lab.sh - practice workspace and self-check for RHCSA Module 03 (files and filesystems).
#
# usage:
#   ./files-lab.sh setup          create the practice files in ~/rhcsa-lab/m03
#   ./files-lab.sh check [N]      check your work (all parts, or only lesson part N = 3..7)
#   ./files-lab.sh reset          delete the practice area (asks first) so you can start over
#   ./files-lab.sh --help
#
# Everything happens inside ONE folder: $RHCSA_LAB/m03 (default: ~/rhcsa-lab/m03).
# Nothing outside that folder is read, changed, or deleted.
set -uo pipefail

LAB_BASE="${RHCSA_LAB:-$HOME/rhcsa-lab}"
LAB="$LAB_BASE/m03"
PASS=0; FAIL=0

usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; }
ok()   { printf '  [ OK ] %s\n' "$*"; PASS=$((PASS + 1)); }
bad()  { printf '  [FAIL] %s\n' "$*"; FAIL=$((FAIL + 1)); }
part() { printf '\n== Part %s: %s ==\n' "$1" "$2"; }

cmd_setup() {
  if [ -e "$LAB" ]; then
    echo "Already exists: $LAB"
    echo "Run './files-lab.sh reset' first if you want a clean start."
    exit 1
  fi
  mkdir -p "$LAB"/{docs,logs,images}
  printf 'Meeting notes\nBuy milk\nCall the bank\n'          > "$LAB/docs/notes.txt"
  printf 'Fix the printer\nRenew the domain\n'                 > "$LAB/docs/todo.txt"
  printf 'Report 2026\nStatus: draft\n'                        > "$LAB/docs/report-2026.txt"
  printf 'INFO start\nINFO ready\nWARN disk 80%%\n'            > "$LAB/logs/app.log"
  printf 'INFO old start\nINFO old stop\n'                     > "$LAB/logs/app.log.1"
  : > "$LAB/images/a.jpg"; : > "$LAB/images/b.jpg"; : > "$LAB/images/c.png"
  echo "Created practice area: $LAB"
  find "$LAB" -mindepth 1 | sort | sed "s|^$LAB/|  |"
  echo
  echo "Next: cd $LAB   and follow the lesson. Check your work with: $0 check"
}

cmd_reset() {
  case "$LAB" in
    "$HOME"/*/m03|"$HOME"/m03) ;;
    *) echo "Refusing: $LAB is not a folder like ~/something/m03."; exit 1 ;;
  esac
  [ -e "$LAB" ] || { echo "Nothing to reset: $LAB does not exist."; exit 0; }
  [ -L "$LAB" ] && { echo "Refusing: $LAB is a symbolic link."; exit 1; }
  case "$PWD" in
    "$LAB"|"$LAB"/*) echo "You are standing inside the practice folder. Run 'cd ~' first, then reset."; exit 1 ;;
  esac
  printf 'Delete %s and everything in it? Type yes: ' "$LAB"
  read -r answer
  [ "$answer" = "yes" ] || { echo "Aborted."; exit 1; }
  rm -rf --one-file-system -- "$LAB"
  echo "Removed $LAB. Run '$0 setup' to start again."
}

check_p3() {
  part 3 "creating and copying"
  if [ -d "$LAB/projects/alpha/src" ] && [ -d "$LAB/projects/alpha/docs" ] && [ -d "$LAB/projects/alpha/tests" ]; then
    ok "projects/alpha/{src,docs,tests} exist"
  else
    bad "projects/alpha/src, docs, tests are not all there (hint: mkdir -p with brace expansion)"
  fi
  if [ -f "$LAB/backup/docs/notes.txt" ] && cmp -s "$LAB/docs/notes.txt" "$LAB/backup/docs/notes.txt"; then
    ok "backup/docs is a copy of docs (notes.txt identical)"
  else
    bad "backup/docs/notes.txt is missing or different (hint: mkdir backup, then cp -a docs backup/)"
  fi
}

check_p4() {
  part 4 "moving and removing"
  if [ -f "$LAB/docs/tasks.txt" ] && [ ! -e "$LAB/docs/todo.txt" ]; then
    ok "todo.txt was renamed to tasks.txt"
  else
    bad "docs/todo.txt should be renamed to docs/tasks.txt (hint: mv)"
  fi
  if [ ! -e "$LAB/logs/app.log.1" ] && [ -f "$LAB/logs/app.log" ]; then
    ok "app.log.1 removed, app.log kept"
  else
    bad "remove logs/app.log.1 but keep logs/app.log (hint: rm, and check with ls first)"
  fi
}

check_p5() {
  part 5 "links"
  local a b n
  a=$(stat -c %i "$LAB/docs/notes.txt" 2>/dev/null)
  b=$(stat -c %i "$LAB/docs/notes-hard.txt" 2>/dev/null)
  n=$(stat -c %h "$LAB/docs/notes.txt" 2>/dev/null)
  if [ -n "$a" ] && [ "$a" = "$b" ] && [ ! -L "$LAB/docs/notes-hard.txt" ] && [ "${n:-0}" -ge 2 ]; then
    ok "docs/notes-hard.txt is a hard link to notes.txt (inode $a, link count $n)"
  else
    bad "docs/notes-hard.txt should be a hard link to docs/notes.txt (hint: ln SOURCE NAME)"
  fi
  if [ -L "$LAB/logs/current.log" ] && [ "$(readlink "$LAB/logs/current.log")" = "app.log" ]; then
    ok "logs/current.log is a symbolic link pointing to app.log"
  else
    bad "logs/current.log should be a symbolic link to app.log (hint: cd logs; ln -s app.log current.log)"
  fi
}

check_p6() {
  part 6 "archives and compression"
  if [ -f "$LAB/backup.tar.gz" ] && tar -tzf "$LAB/backup.tar.gz" 2>/dev/null | grep -q '^docs/notes.txt$'; then
    ok "backup.tar.gz exists and contains docs/notes.txt"
  else
    bad "backup.tar.gz should be a gzip tar of docs (hint: tar -czf backup.tar.gz docs)"
  fi
  if [ -f "$LAB/restore/docs/notes.txt" ] && cmp -s "$LAB/docs/notes.txt" "$LAB/restore/docs/notes.txt"; then
    ok "archive was unpacked into restore/ (notes.txt identical)"
  else
    bad "unpack the archive into restore/ (hint: mkdir restore; tar -xzf backup.tar.gz -C restore)"
  fi
}

check_p7() {
  part 7 "editing text"
  if grep -qx 'Status: reviewed' "$LAB/docs/report-2026.txt" 2>/dev/null; then
    ok "report-2026.txt now says 'Status: reviewed'"
  else
    bad "edit docs/report-2026.txt so the status line reads exactly: Status: reviewed"
  fi
}

cmd_check() {
  [ -d "$LAB" ] || { echo "No practice area. Run: $0 setup"; exit 1; }
  local which="${1:-all}"
  case "$which" in
    all) check_p3; check_p4; check_p5; check_p6; check_p7 ;;
    3) check_p3 ;; 4) check_p4 ;; 5) check_p5 ;; 6) check_p6 ;; 7) check_p7 ;;
    *) echo "Part must be 3, 4, 5, 6 or 7 (or leave it out for all)."; exit 2 ;;
  esac
  printf '\nSummary: %d passed, %d not yet\n' "$PASS" "$FAIL"
  [ "$FAIL" -eq 0 ]
}

case "${1:-}" in
  setup) cmd_setup ;;
  check) cmd_check "${2:-all}" ;;
  reset) cmd_reset ;;
  -h|--help|"") usage ;;
  *) echo "Unknown command: $1"; usage; exit 2 ;;
esac
