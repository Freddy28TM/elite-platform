#!/usr/bin/env bash
# free-space.sh - read-only report of what is using disk space on / and what can move to /data.
# It deletes and moves NOTHING. It prints suggested commands for you to review.
set -uo pipefail

echo "== Disk =="
df -h / /data 2>/dev/null

echo
echo "== Largest folders in your home =="
du -xh --max-depth=2 "$HOME" 2>/dev/null | sort -rh | head -15

echo
echo "== Caches (safe to clear, they rebuild) =="
du -sh "$HOME/.cache/mozilla" "$HOME/.cache/BraveSoftware" "$HOME/.cache/pip" /var/cache/apt 2>/dev/null

echo
echo "== Big folders that can move to /data and be replaced by a symlink =="
du -sh "$HOME/.local/nuclei-templates" "$HOME/.local/share/torbrowser" \
       "$HOME/.local/share/caido" "$HOME/.local/share/containers" 2>/dev/null

echo
echo "== Containers (what podman or docker holds) =="
if command -v podman >/dev/null 2>&1; then podman system df 2>/dev/null; fi
if command -v docker >/dev/null 2>&1; then docker system df 2>/dev/null; fi

cat <<'TXT'

== Suggested actions (nothing was run) ==
1. Clear caches (safe):
     sudo apt-get clean
     rm -rf ~/.cache/mozilla ~/.cache/BraveSoftware ~/.cache/pip
2. Move re-downloadable folders to /data and link them back (example):
     mkdir -p /data/tools && mv ~/.local/nuclei-templates /data/tools/ \
       && ln -s /data/tools/nuclei-templates ~/.local/nuclei-templates
3. Containers: run `podman system df -v` first and check what each volume holds
   BEFORE removing anything. Volumes can contain databases.
TXT
