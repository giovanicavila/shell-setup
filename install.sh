#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
case ${1-} in '') dry=0 ;; --dry-run) dry=1 ;; *) echo 'Usage: bash install.sh [--dry-run]' >&2; exit 2 ;; esac
[[ $(uname -s) == Linux ]] || { echo 'Linux or WSL is required.' >&2; exit 1; }
case $(uname -m) in x86_64|aarch64) ;; *) echo 'Supported architectures: x86_64 and aarch64.' >&2; exit 1 ;; esac
printf 'Detected %s / %s\n' "$(uname -s)" "$(uname -m)"
if (( dry )); then
  echo 'Dry run: no files, packages, or settings will be modified.'
  bash "$root/scripts/install-tools.sh" --dry-run
  bash "$root/scripts/configure-shell.sh" --dry-run
  exit
fi
bash "$root/scripts/install-tools.sh"
bash "$root/scripts/configure-shell.sh"
bash "$root/doctor.sh"
echo 'Installation complete. Start a new interactive Bash session.'
