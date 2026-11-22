#!/usr/bin/env bash
# new-lesson.sh - create the next numbered lesson from 12-templates/lesson.md.
# usage: ./11-scripts/new-lesson.sh <folder> "<Lesson Title>"
# Example: ./11-scripts/new-lesson.sh 02-linux/rhcsa-study/03-files-and-filesystems/lessons "Hard and Soft Links"
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="${1:-}"
TITLE="${2:-}"
if [ -z "$DIR" ] || [ -z "$TITLE" ]; then sed -n '2,4p' "$0"; exit 2; fi

TEMPLATE="$REPO_ROOT/12-templates/lesson.md"
[ -f "$TEMPLATE" ] || { echo "Missing template: $TEMPLATE"; exit 1; }

case "$DIR" in /*) ;; *) DIR="$REPO_ROOT/$DIR" ;; esac
mkdir -p "$DIR"

count=$(find "$DIR" -maxdepth 1 -name '[0-9][0-9]-*.md' | wc -l)
num=$(printf '%02d' $((count + 1)))
slug=$(printf '%s' "$TITLE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]\{1,\}/-/g; s/^-//; s/-$//')
FILE="$DIR/$num-$slug.md"
[ ! -e "$FILE" ] || { echo "Already exists: $FILE"; exit 1; }

title_esc=$(printf '%s' "$TITLE" | sed 's/[&|\\]/\\&/g')
sed -e "s|{{TITLE}}|$title_esc|g" -e "s|{{DATE}}|$(date +%F)|g" "$TEMPLATE" > "$FILE"

echo "Created: $FILE"
echo "Follow 01-docs/STYLE-GUIDE.md. Mark it 'complete' only after the review checklist passes."
