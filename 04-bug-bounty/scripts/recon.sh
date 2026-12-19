#!/usr/bin/env bash
# recon.sh - passive-first reconnaissance for an in-scope bug bounty target.
#
# Replaces recon.sh v1, recon_v2.sh, subdomain_enum.sh and clean_subdomains.sh
# (all wrote to a path that no longer exists). Scope-first: refuses to run
# unless the target has a SCOPE.md, created by ./11-scripts/new-target.sh.
#
# Steps: subdomains (subfinder, assetfinder, amass passive) -> clean ->
#        live hosts (httpx-toolkit, rate-limited) -> archived URLs (gau,
#        waybackurls) -> technology fingerprint. Missing tools are skipped.
#
# Output: 04-bug-bounty/targets/<group>/<target>/recon/<timestamp>/ (gitignored).
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: recon.sh [--rate N] [--no-amass] <target-domain>

  <target-domain>  must have 04-bug-bounty/targets/*/<target-domain>/SCOPE.md
  --rate N         max requests/second for active probing (default 10)
  --no-amass       skip amass (slow)
  -h, --help       this help

Read the target's SCOPE.md first: it must allow automated testing, and its
rate limit wins over --rate.
EOF
}

RATE=10
AMASS=1
TARGET=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --rate) RATE="${2:?--rate needs a number}"; shift 2 ;;
    --no-amass) AMASS=0; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) TARGET="$1"; shift ;;
  esac
done
[[ -n "$TARGET" ]] || { usage >&2; exit 2; }
[[ "$RATE" =~ ^[0-9]+$ && "$RATE" -gt 0 ]] || { echo "--rate must be a positive integer" >&2; exit 2; }
# A bare domain only: blocks paths, option injection and shell metacharacters.
[[ "$TARGET" =~ ^([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}$ ]] \
  || { echo "not a valid domain: $TARGET" >&2; exit 2; }

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGETS="$HERE/../targets"
shopt -s nullglob
scope=( "$TARGETS"/*/"$TARGET"/[Ss][Cc][Oo][Pp][Ee].[Mm][Dd] )
shopt -u nullglob
if [[ ${#scope[@]} -eq 0 ]]; then
  echo "No SCOPE.md for $TARGET under 04-bug-bounty/targets/." >&2
  echo "Create it first:  ./11-scripts/new-target.sh $TARGET <programme-url>" >&2
  exit 1
fi
TDIR="$(dirname "${scope[0]}")"
OUT="$TDIR/recon/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"

have() { command -v "$1" >/dev/null 2>&1; }
step() { printf '\n[+] %s\n' "$*"; }
skip() { printf '    (skipped: %s not installed)\n' "$1"; }
count() { if [[ -f "$1" ]]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }

echo "Target:  $TARGET"
echo "Scope:   ${scope[0]#"$HERE/../"}"
echo "Output:  ${OUT#"$HERE/../"}"
echo "Rate:    $RATE req/s (check SCOPE.md)"

step "Subdomain enumeration (passive)"
: > "$OUT/subdomains_raw.txt"
if have subfinder;  then subfinder -d "$TARGET" -silent >> "$OUT/subdomains_raw.txt" 2>/dev/null || true; else skip subfinder; fi
if have assetfinder; then assetfinder --subs-only "$TARGET" >> "$OUT/subdomains_raw.txt" 2>/dev/null || true; else skip assetfinder; fi
if [[ $AMASS == 1 ]]; then
  if have amass; then amass enum -passive -d "$TARGET" >> "$OUT/subdomains_raw.txt" 2>/dev/null || true; else skip amass; fi
fi
echo "    raw: $(count "$OUT/subdomains_raw.txt")"

step "Cleaning (in-domain only, drop CDN/noise patterns)"
target_re="${TARGET//./\\.}"     # escape dots: example.com must not match exampleXcom
tr 'A-Z' 'a-z' < "$OUT/subdomains_raw.txt" \
  | sed 's/^\*\.//' \
  | grep -E "(^|\.)${target_re}\$" \
  | grep -vE '\.(w|colo|static|unused)\.' \
  | grep -vE '^[a-z0-9]{15,}\.' \
  | sort -u > "$OUT/subdomains.txt" || true
echo "    clean: $(count "$OUT/subdomains.txt")"

step "Live hosts"
if have httpx-toolkit && [[ -s "$OUT/subdomains.txt" ]]; then
  httpx-toolkit -silent -rl "$RATE" -l "$OUT/subdomains.txt" -o "$OUT/live_hosts.txt" 2>/dev/null || true
elif ! have httpx-toolkit; then skip httpx-toolkit; fi
echo "    live: $(count "$OUT/live_hosts.txt")"

step "Archived URLs (passive)"
: > "$OUT/urls.txt"
if [[ -s "$OUT/live_hosts.txt" ]]; then
  if have gau; then gau --threads 5 < "$OUT/live_hosts.txt" >> "$OUT/urls.txt" 2>/dev/null || true; else skip gau; fi
  if have waybackurls; then waybackurls < "$OUT/live_hosts.txt" >> "$OUT/urls.txt" 2>/dev/null || true; else skip waybackurls; fi
  sort -u "$OUT/urls.txt" -o "$OUT/urls.txt"
fi
echo "    urls: $(count "$OUT/urls.txt")"

step "Technology fingerprint"
if have httpx-toolkit && [[ -s "$OUT/live_hosts.txt" ]]; then
  httpx-toolkit -silent -rl "$RATE" -tech-detect -l "$OUT/live_hosts.txt" -o "$OUT/tech.txt" 2>/dev/null || true
fi
echo "    fingerprinted: $(count "$OUT/tech.txt")"

printf '\nDone. Results: %s\n' "$OUT"
