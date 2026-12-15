#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
export PATH="$HOME/.local/bin:$PATH"
tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
for tool in starship eza fzf zoxide; do command -v "$tool" >/dev/null; done
if command -v bat >/dev/null; then bat_cmd=bat; else bat_cmd=batcat; fi
mkdir -p "$tmp/repo/sub"
cd "$tmp/repo"
git init -q
git config user.name 'Terminal Setup Test'
git config user.email 'test@example.invalid'
printf 'base\n' > tracked
git add tracked
git commit -qm initial
printf 'changed\n' >> tracked
printf 'new\n' > untracked
STARSHIP_CONFIG="$root/config/starship-ascii.toml" starship prompt --status 1 --cmd-duration 3000 > "$tmp/prompt"
grep -q 'git:' "$tmp/prompt"
grep -q 'M1' "$tmp/prompt"
grep -q '?1' "$tmp/prompt"
grep -q 'exit:' "$tmp/prompt"
eza -lah --icons=auto --git >/dev/null
eza --tree --level=2 --icons=auto >/dev/null
printf 'alpha\nbeta\n' | fzf --filter beta | grep -qx beta
export _ZO_DATA_DIR="$tmp/zoxide"
zoxide add "$tmp/repo/sub"
[[ $(zoxide query sub) == "$tmp/repo/sub" ]]
"$bat_cmd" --paging=never --color=never tracked | grep -q changed
echo 'Integration tests passed.'
