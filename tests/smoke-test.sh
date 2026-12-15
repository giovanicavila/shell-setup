#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home" XDG_STATE_HOME="$tmp/state" XDG_DATA_HOME="$tmp/data"
mkdir -p "$HOME"
printf '# existing setting\nexport KEEP_ME=yes\n' > "$HOME/.bashrc"
for file in "$root"/*.sh "$root"/scripts/*.sh "$root"/config/bash/*; do bash -n "$file"; done
before=$(find "$tmp" -type f | wc -l)
bash "$root/install.sh" --dry-run
[[ $(find "$tmp" -type f | wc -l) == "$before" ]]
bash "$root/scripts/configure-shell.sh"
cp "$HOME/.bashrc" "$tmp/first-bashrc"
bash "$root/scripts/configure-shell.sh"
cmp "$tmp/first-bashrc" "$HOME/.bashrc"
[[ $(grep -Fxc '# >>> terminal-setup >>>' "$HOME/.bashrc") == 1 ]]
grep -Fq 'export KEEP_ME=yes' "$HOME/.bashrc"
[[ $(bash -c 'source "$HOME/.bashrc"; echo "$KEEP_ME"') == yes ]]
backup=$(find "$XDG_STATE_HOME/terminal-setup" -type f | head -n 1)
bash "$root/uninstall.sh"
! grep -Fq '# >>> terminal-setup >>>' "$HOME/.bashrc"
grep -Fq 'export KEEP_ME=yes' "$HOME/.bashrc"
bash "$root/uninstall.sh" --restore "$backup"
grep -Fq 'export KEEP_ME=yes' "$HOME/.bashrc"
echo 'Smoke tests passed.'
