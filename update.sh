#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
[[ $# == 0 ]] || { echo 'Usage: bash update.sh' >&2; exit 2; }
echo 'Update repository files with git pull, then run this script.'
echo 'Refreshing tools installed by this project; system packages are managed by apt.'
bash "$root/scripts/install-tools.sh" --update
bash "$root/scripts/configure-shell.sh"
bash "$root/doctor.sh"
