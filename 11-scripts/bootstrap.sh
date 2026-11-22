#!/usr/bin/env bash
# bootstrap.sh - set up (or verify) the Elite Platform on this machine.
# Safe to re-run. Installs nothing unless you pass --install.
#   ./11-scripts/bootstrap.sh            check, create folders and links
#   ./11-scripts/bootstrap.sh --install  also install missing tools from 13-configs/tools.manifest
# Set LAB_DATA=/some/path to choose where big non-git files live (default: /data, else ~/lab-data).
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$REPO_ROOT/13-configs/tools.manifest"
INSTALL=0

for arg in "$@"; do
  case "$arg" in
    --install) INSTALL=1 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg (try --help)"; exit 2 ;;
  esac
done

step() { printf '\n[+] %s\n' "$*"; }
warn() { printf '[!] %s\n' "$*"; }

step "Checking operating system"
if [ -f /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  echo "    ${PRETTY_NAME:-unknown}"
  case "${ID:-} ${ID_LIKE:-}" in
    *debian*|*parrot*|*kali*|*ubuntu*) ;;
    *) warn "Built for Debian-based systems (Parrot, Kali, Debian). Install steps may differ here." ;;
  esac
fi

step "Choosing the data directory (big and private files live here, not in git)"
if [ -z "${LAB_DATA:-}" ]; then
  if mountpoint -q /data 2>/dev/null && [ -w /data ]; then
    LAB_DATA=/data
  else
    LAB_DATA="$HOME/lab-data"
  fi
fi
mkdir -p "$LAB_DATA"
echo "    LAB_DATA=$LAB_DATA"
for d in wordlists evidence vm-images samples backups tools ai; do
  mkdir -p "$LAB_DATA/$d"
done

step "Creating convenience links in $HOME (only where nothing exists yet)"
for d in wordlists evidence vm-images samples backups tools ai; do
  if [ -e "$HOME/$d" ] || [ -L "$HOME/$d" ]; then
    echo "    exists: ~/$d"
  else
    ln -s "$LAB_DATA/$d" "$HOME/$d" && echo "    linked: ~/$d -> $LAB_DATA/$d"
  fi
done

step "Making sure the repository folders exist"
for d in 00-progress 01-docs 02-linux 03-networking 04-bug-bounty 05-reverse-engineering \
         06-red-team 07-blue-team 08-grc 09-infrastructure 10-tools 11-scripts \
         12-templates 13-configs 14-documentation 15-logs; do
  mkdir -p "$REPO_ROOT/$d"
done
mkdir -p "$REPO_ROOT/04-bug-bounty/targets/01-active" "$REPO_ROOT/04-bug-bounty/targets/02-old"
echo "    done"

step "Checking tools (list: 13-configs/tools.manifest)"
missing=0
installed=0
if [ ! -f "$MANIFEST" ]; then
  warn "Manifest not found: $MANIFEST"
else
  while IFS='|' read -r name check method pkg purpose; do
    case "$name" in ''|\#*) continue ;; esac
    if command -v "$check" >/dev/null 2>&1 || [ -x "$HOME/go/bin/$check" ]; then
      printf '    ok       %-14s %s\n' "$name" "$purpose"
      continue
    fi
    missing=$((missing + 1))
    printf '    MISSING  %-14s %s\n' "$name" "$purpose"
    [ "$INSTALL" -eq 1 ] || continue
    case "$method" in
      apt)
        if sudo apt-get install -y "$pkg" </dev/null; then installed=$((installed + 1)); else warn "      apt install failed for $pkg"; fi ;;
      go)
        if command -v go >/dev/null 2>&1; then
          if go install "$pkg" </dev/null; then installed=$((installed + 1)); else warn "      go install failed for $pkg"; fi
        else
          warn "      needs Go first: sudo apt-get install -y golang"
        fi ;;
      *) warn "      manual install: see 10-tools/README.md" ;;
    esac
  done < "$MANIFEST"
fi

step "Summary"
echo "    missing tools : $missing"
if [ "$INSTALL" -eq 1 ]; then
  echo "    installed now : $installed"
elif [ "$missing" -gt 0 ]; then
  echo "    run again with --install to install them"
fi
case ":$PATH:" in
  *":$HOME/go/bin:"*) ;;
  *) echo "    note: add Go tools to your PATH:  echo 'export PATH=\"\$HOME/go/bin:\$PATH\"' >> ~/.bashrc" ;;
esac
echo "    next: ./11-scripts/lab-doctor.sh"
