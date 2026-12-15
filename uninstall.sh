#!/usr/bin/env bash
set -euo pipefail
rc=$HOME/.bashrc
state=${XDG_STATE_HOME:-$HOME/.local/state}/terminal-setup
case ${1-} in
  '')
    [[ -f $rc ]] || { echo 'No .bashrc found.'; exit; }
    start='# >>> terminal-setup >>>'; end='# <<< terminal-setup <<<'
    starts=$(grep -Fxc "$start" "$rc" || true); ends=$(grep -Fxc "$end" "$rc" || true)
    (( starts == ends && starts <= 1 )) || { echo 'Malformed managed block; remove it manually.' >&2; exit 1; }
    (( starts == 1 )) || { echo 'No managed block found.'; exit; }
    awk -v s="$start" -v e="$end" '$0==s {inside=1; next} $0==e {if (!inside) exit 1; inside=0} END {if (inside) exit 1}' "$rc" || { echo 'Malformed block order.' >&2; exit 1; }
    mkdir -p "$state"
    cp -p -- "$rc" "$state/bashrc.before-uninstall.$(date +%Y%m%d%H%M%S).$$"
    tmp=$(mktemp "$HOME/.bashrc.terminal-setup.XXXXXX"); trap 'rm -f -- "$tmp"' EXIT
    awk -v s="$start" -v e="$end" '$0==s {skip=1; next} $0==e {skip=0; next} !skip {print}' "$rc" > "$tmp"
    chmod --reference="$rc" "$tmp"
    mv -f -- "$tmp" "$rc"; trap - EXIT
    echo 'Removed the managed block. Installed packages and backups were retained.'
    ;;
  --restore)
    [[ $# == 2 && -f $2 ]] || { echo 'Usage: bash uninstall.sh --restore /path/to/backup' >&2; exit 2; }
    echo 'Restoring a full backup replaces the current .bashrc; a copy of the current file will be saved.'
    mkdir -p "$state"
    [[ ! -e $rc ]] || cp -p -- "$rc" "$state/bashrc.before-restore.$(date +%Y%m%d%H%M%S).$$"
    cp -p -- "$2" "$rc"
    echo "Restored $rc."
    ;;
  *) echo 'Usage: bash uninstall.sh [--restore /path/to/backup]' >&2; exit 2 ;;
esac
