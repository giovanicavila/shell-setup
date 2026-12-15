#!/usr/bin/env bash
set -euo pipefail
dry=0; update=0
case ${1-} in '') ;; --dry-run) dry=1 ;; --update) update=1 ;; *) echo 'Usage: install-tools.sh [--dry-run|--update]' >&2; exit 2 ;; esac
missing=()
for pair in 'curl:curl' 'tar:tar' 'xz:xz-utils' 'git:git' 'fzf:fzf' 'zoxide:zoxide'; do
  cmd=${pair%%:*}; package=${pair#*:}; command -v "$cmd" >/dev/null 2>&1 || missing+=("$package")
done
command -v bat >/dev/null 2>&1 || command -v batcat >/dev/null 2>&1 || missing+=(bat)
[[ -r /usr/share/bash-completion/bash_completion || -r /etc/bash_completion ]] || missing+=(bash-completion)
if (("${#missing[@]}")); then
  printf 'System packages needed: %s\n' "${missing[*]}"
  if (( ! dry )); then
    command -v apt-get >/dev/null || { echo 'Install the listed packages with your distribution package manager, then retry.' >&2; exit 1; }
    if (( EUID == 0 )); then elevate=(); else elevate=(sudo); command -v sudo >/dev/null || { echo 'sudo is required to install system packages.' >&2; exit 1; }; fi
    "${elevate[@]}" apt-get update
    "${elevate[@]}" apt-get install -y "${missing[@]}"
  fi
fi
bin=$HOME/.local/bin
data=${XDG_DATA_HOME:-$HOME/.local/share}
state=${XDG_STATE_HOME:-$HOME/.local/state}/terminal-setup
for tool in starship eza; do
  if (( update )) && [[ -f $state/installed-$tool && -x $bin/$tool ]]; then :
  elif command -v "$tool" >/dev/null 2>&1 || [[ -e $bin/$tool ]]; then continue; fi
  echo "Install $tool into $bin from its official release."
  (( dry )) && continue
  mkdir -p "$bin"
  tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
  if [[ $tool == starship ]]; then
    curl -fsSL https://starship.rs/install.sh -o "$tmp/install.sh"
    sh "$tmp/install.sh" --yes --bin-dir "$bin"
  else
    arch=$(uname -m)
    curl -fsSL "https://github.com/eza-community/eza/releases/latest/download/eza_${arch}-unknown-linux-gnu.tar.gz" -o "$tmp/eza.tar.gz"
    tar -xzf "$tmp/eza.tar.gz" -C "$tmp"
    install -m 755 "$tmp/eza" "$bin/eza"
  fi
  mkdir -p "$state"
  : > "$state/installed-$tool"
  rm -rf -- "$tmp"; trap - EXIT
done
if [[ ! -e $data/blesh ]] || { (( update )) && [[ -f $state/installed-blesh ]]; }; then
  echo "Install ble.sh into $data/blesh from its official nightly release."
  if (( ! dry )); then
    tmp=$(mktemp -d); trap 'rm -rf -- "$tmp"' EXIT
    curl -fsSL https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz -o "$tmp/ble.tar.xz"
    tar -xJf "$tmp/ble.tar.xz" -C "$tmp"
    mkdir -p "$data"
    bash "$tmp/ble-nightly/ble.sh" --install "$data"
    mkdir -p "$state"
    : > "$state/installed-blesh"
    rm -rf -- "$tmp"; trap - EXIT
  fi
fi
