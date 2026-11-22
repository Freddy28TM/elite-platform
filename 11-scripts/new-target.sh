#!/usr/bin/env bash
# new-target.sh - create a scope-first workspace for a real target.
# usage: ./11-scripts/new-target.sh <name> [program-policy-url]
# Creates 04-bug-bounty/targets/01-active/<name>/ with SCOPE.md from the template.
# It will not continue until you confirm that you will read the policy first.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME="${1:-}"
URL="${2:-}"

if [ -z "$NAME" ] || [ "$NAME" = "-h" ] || [ "$NAME" = "--help" ]; then
  sed -n '2,5p' "$0"; exit 2
fi
case "$NAME" in
  *[!A-Za-z0-9._-]*) echo "Use only letters, numbers, dot, underscore, dash in the name."; exit 2 ;;
esac

DIR="$REPO_ROOT/04-bug-bounty/targets/01-active/$NAME"
TEMPLATE="$REPO_ROOT/12-templates/target-scope.md"
[ -f "$TEMPLATE" ] || { echo "Missing template: $TEMPLATE"; exit 1; }
[ ! -e "$DIR" ] || { echo "Already exists: $DIR"; exit 1; }

cat <<'MSG'

Before creating a target workspace:
  1. Open the program's OFFICIAL policy page.
  2. Record scope and rules in SCOPE.md BEFORE sending any traffic.
  3. Note whether automation and AI tools are allowed. Some programs forbid them.

MSG
printf "Type exactly 'I will read the policy first' to continue: "
read -r answer
[ "$answer" = "I will read the policy first" ] || { echo "Aborted."; exit 1; }

mkdir -p "$DIR"/{recon,scans,evidence,findings,notes}
url_esc=$(printf '%s' "$URL" | sed 's/[&|\\]/\\&/g')
sed -e "s|{{TARGET}}|$NAME|g" -e "s|{{URL}}|$url_esc|g" -e "s|{{DATE}}|$(date +%F)|g" "$TEMPLATE" > "$DIR/SCOPE.md"

echo
echo "Created: $DIR"
echo "Next:"
echo "  1. Fill in $DIR/SCOPE.md and make a go / no-go decision."
echo "  2. Keep recon, scans, evidence in that folder. It is ignored by git."
echo "  3. Work through 12-templates/engagement-checklist.md."
