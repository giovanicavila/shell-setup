#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
dry=0; [[ ${1-} == --dry-run ]] && dry=1
[[ ${1-} == '' || ${1-} == --dry-run ]] || exit 2
rc=$HOME/.bashrc
state=${XDG_STATE_HOME:-$HOME/.local/state}/terminal-setup
start='# >>> terminal-setup >>>'; end='# <<< terminal-setup <<<'
if [[ -e $rc ]]; then
  starts=$(grep -Fxc "$start" "$rc" || true); ends=$(grep -Fxc "$end" "$rc" || true)
  if (( starts != ends || starts > 1 )); then echo 'Malformed terminal-setup block in .bashrc; fix it before continuing.' >&2; exit 1; fi
  if (( starts == 1 )); then
    awk -v s="$start" -v e="$end" '$0==s {inside=1; next} $0==e {if (!inside) exit 1; inside=0} END {if (inside) exit 1}' "$rc" || { echo 'Malformed block order.' >&2; exit 1; }
  fi
fi
if (( dry )); then printf 'Would back up and update %s; source configuration from %s\n' "$rc" "$root"; exit; fi
mkdir -p "$state"
if [[ -e $rc ]]; then cp -p -- "$rc" "$state/bashrc.$(date +%Y%m%d%H%M%S).$$"; fi
tmp=$(mktemp "$HOME/.bashrc.terminal-setup.XXXXXX"); trap 'rm -f -- "$tmp"' EXIT
if [[ -e $rc ]]; then awk -v s="$start" -v e="$end" '$0==s {skip=1; next} $0==e {skip=0; next} !skip {print}' "$rc" > "$tmp"; fi
printf '%s\n' "$start" >> "$tmp"
printf '[[ $- != *i* ]] || source %q\n' "$root/config/bash/bashrc" >> "$tmp"
printf '%s\n' "$end" >> "$tmp"
if [[ -e $rc ]]; then chmod --reference="$rc" "$tmp"; else chmod 644 "$tmp"; fi
mv -f -- "$tmp" "$rc"; trap - EXIT
printf 'Updated %s (backups: %s).\n' "$rc" "$state"
