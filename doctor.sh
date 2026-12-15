#!/usr/bin/env bash
set -uo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
export PATH="$HOME/.local/bin:$PATH"
fail=0
for tool in bash git curl starship eza fzf zoxide; do
  if command -v "$tool" >/dev/null 2>&1; then printf '[OK] %s: %s\n' "$tool" "$(command -v "$tool")"
  else printf '[MISSING] %s\n' "$tool"; fail=1; fi
done
if command -v bat >/dev/null || command -v batcat >/dev/null; then echo '[OK] bat'
else echo '[MISSING] bat or batcat'; fail=1; fi
if [[ -r ${XDG_DATA_HOME:-$HOME/.local/share}/blesh/ble.sh ]]; then echo '[OK] ble.sh'
else echo '[MISSING] ble.sh'; fail=1; fi
if [[ -r /usr/share/bash-completion/bash_completion || -r /etc/bash_completion ]]; then echo '[OK] bash-completion'
else echo '[MISSING] bash-completion'; fail=1; fi
if command -v eza >/dev/null && ! eza --help | grep -q -- '--icons'; then echo '[ERROR] eza does not support --icons'; fail=1; fi
if command -v starship >/dev/null; then
  if STARSHIP_CONFIG="$root/config/starship.toml" starship explain >/dev/null 2>&1; then echo '[OK] Starship configuration'
  else echo '[ERROR] Starship configuration'; fail=1; fi
fi
exit "$fail"
