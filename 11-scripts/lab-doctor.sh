#!/usr/bin/env bash
# lab-doctor.sh - read-only health check for the lab. Changes nothing.
# Checks: disk space, repository state, public-repo safety, target scope files, tools.
# Exit code is 1 if any [FAIL] was printed.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$REPO_ROOT/13-configs/tools.manifest"
PASS=0; WARN=0; FAIL=0

ok()      { printf '  [ OK ] %s\n' "$*"; PASS=$((PASS + 1)); }
warn()    { printf '  [WARN] %s\n' "$*"; WARN=$((WARN + 1)); }
bad()     { printf '  [FAIL] %s\n' "$*"; FAIL=$((FAIL + 1)); }
section() { printf '\n== %s ==\n' "$*"; }

section "Disk"
for mp in / /data; do
  [ "$mp" = "/" ] || mountpoint -q "$mp" 2>/dev/null || continue
  use=$(df --output=pcent "$mp" | tail -1 | tr -dc '0-9')
  avail=$(df -h --output=avail "$mp" | tail -1 | tr -d ' ')
  if [ "${use:-0}" -ge 90 ]; then
    bad "$mp is ${use}% full ($avail free). Run ./11-scripts/free-space.sh"
  elif [ "${use:-0}" -ge 80 ]; then
    warn "$mp is ${use}% full ($avail free)"
  else
    ok "$mp is ${use}% full ($avail free)"
  fi
done

section "Repository"
cd "$REPO_ROOT" || exit 1
if git rev-parse --git-dir >/dev/null 2>&1; then
  ok "git repository found"
  dirty=$(git status --short | wc -l)
  if [ "$dirty" -eq 0 ]; then ok "working tree clean"; else warn "$dirty uncommitted change(s): git status"; fi
  ahead=$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)
  if [ "${ahead:-0}" -gt 0 ]; then warn "$ahead commit(s) not pushed"; fi
  if command -v gh >/dev/null 2>&1; then
    vis=$(gh repo view --json visibility -q .visibility 2>/dev/null || true)
    [ -n "$vis" ] && ok "GitHub visibility: $vis"
  fi
else
  bad "not a git repository"
fi

section "Public-repo safety (tracked files only)"
sens=$(git ls-files 2>/dev/null | grep -Ei '\.(har|pcap|pcapng|pem|key|kdbx)$|(^|/)\.env$|credentials|(^|/)evidence/|urls\.txt$|subdomains.*\.txt$|live_hosts' || true)
if [ -z "$sens" ]; then
  ok "no sensitive-looking files are tracked"
else
  bad "sensitive-looking files are tracked (untrack with: git rm --cached <file>):"
  printf '%s\n' "$sens" | sed 's/^/         /'
fi
leaks=$(git grep -nEI '(AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|xox[baprs]-[A-Za-z0-9-]{10,})' 2>/dev/null | head -5 || true)
if [ -z "$leaks" ]; then
  ok "no obvious secrets in tracked files"
else
  bad "possible secrets found in tracked files:"
  printf '%s\n' "$leaks" | sed 's/^/         /'
fi

section "Targets (no scope file means no testing)"
found=0
for t in "$REPO_ROOT"/04-bug-bounty/targets/01-active/*/; do
  [ -d "$t" ] || continue
  found=1
  n=$(basename "$t")
  if [ -f "$t/SCOPE.md" ] || [ -f "$t/scope.md" ]; then
    f="$t/SCOPE.md"; [ -f "$f" ] || f="$t/scope.md"
    if grep -qi 'automation allowed' "$f"; then
      ok "$n: scope file present and records automation rules"
    else
      warn "$n: scope file exists but does not record automation / AI-tool rules (use 12-templates/target-scope.md)"
    fi
  else
    bad "$n: no SCOPE.md. Do not test until it exists."
  fi
done
[ "$found" -eq 1 ] || ok "no active targets"

section "Tools"
if [ -f "$MANIFEST" ]; then
  miss=""
  while IFS='|' read -r name check _ _ _; do
    case "$name" in ''|\#*) continue ;; esac
    command -v "$check" >/dev/null 2>&1 || [ -x "$HOME/go/bin/$check" ] || miss="$miss $name"
  done < "$MANIFEST"
  if [ -z "$miss" ]; then ok "all tools in the manifest are installed"; else warn "missing:$miss (run ./11-scripts/bootstrap.sh --install)"; fi
else
  warn "no tool manifest at 13-configs/tools.manifest"
fi

printf '\nSummary: %d ok, %d warning(s), %d failure(s)\n' "$PASS" "$WARN" "$FAIL"
[ "$FAIL" -eq 0 ]
