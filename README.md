<div align="center">

![Terminal Setup banner](assets/banner.svg)

**A compact, Tokyo Night inspired Bash environment for Linux and WSL2.**

![Bash](https://img.shields.io/badge/shell-Bash-7aa2f7?style=flat-square)
![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20WSL2-9ece6a?style=flat-square)
![Theme](https://img.shields.io/badge/theme-Tokyo%20Night-bb9af7?style=flat-square)

</div>

## Contents

- [Overview](#overview)
- [Features](#features)
- [Terminal Preview](#terminal-preview)
- [Technology Stack](#technology-stack)
- [Requirements](#requirements)
- [Installation](#installation)
- [Available Commands](#available-commands)
- [Aliases and Keybindings](#aliases-and-keybindings)
- [Customization](#customization)
- [Repository Structure](#repository-structure)
- [Troubleshooting](#troubleshooting)
- [Uninstallation](#uninstallation)

## Overview

Install a focused interactive Bash setup without replacing your existing shell configuration. A marked block in `~/.bashrc` sources the configuration in this checkout, so keep the checkout in place. Scripts and non-interactive Bash do not load the customization.

Windows Terminal and VS Code are terminal applications; Bash is the shell running inside them. This project configures Bash on Linux, including Ubuntu on WSL. Starship is the prompt that displays your directory and other context inside Bash. On Windows, open an Ubuntu/WSL session to use this setup; PowerShell and other Windows shells remain available separately.

## Features

- A compact, two-line Starship prompt with directory, Git state, language versions, virtual environment, Google Cloud project, duration and failure status when relevant.
- ble.sh history suggestions, syntax highlighting and completion menus, with its fzf compatibility integration.
- Search with fzf, jump with zoxide, and explore files with eza and bat.
- Backups, a non-mutating dry run, repeatable configuration, a removable block and an ASCII fallback.

## Terminal Preview

The following images are **illustrations**, not screenshots or recordings. The exact output, suggestions, icons and colors depend on your terminal, font and session.

![Illustration of the Starship prompt and ble.sh suggestions and completion](assets/prompt-and-completion.svg)

Starship places useful context on the prompt, while ble.sh adds suggestions, highlighting and a completion menu as you type.

![Illustrations of eza, fzf, zoxide and bat in a terminal](assets/tools-in-action.svg)

eza makes directory structures easier to scan, fzf helps locate files and history, zoxide recalls frequently visited directories, and bat highlights source files.

For example, a prompt can look like this:

```text
󰉋 projects/atlas   main  M2 +1 ?1   v3.12.0 (.venv)  󰔟 3s
❯ git status
```

`M` means modified, `+` staged and `?` untracked. No real interactive recording is included.

## Technology Stack

| Tool | Purpose | Example |
| --- | --- | --- |
| Bash and bash-completion | Shell and contextual completion | `git che<Tab>` |
| [Starship](https://starship.rs/) | Context-aware prompt | `starship explain` |
| [ble.sh](https://github.com/akinomyoga/ble.sh) | Suggestions, highlighting and menus | Type a previous command; press Right to accept a suggestion |
| [eza](https://github.com/eza-community/eza) | Listings and trees | `ll`, `lt3` |
| [fzf](https://github.com/junegunn/fzf) | Interactive search | `Ctrl-R` or `fzf` |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | Directory navigation | Visit a directory, then `z name` or `zi name` |
| [bat](https://github.com/sharkdp/bat) | Highlighted file viewer | `bat README.md` |
| [JetBrainsMono Nerd Font Mono](https://www.nerdfonts.com/font-downloads) | Terminal glyphs | Select it in your terminal settings |

## Requirements

- Ubuntu or WSL2 on x86_64 or aarch64. Other Linux distributions require installing the missing system packages with their package manager before running the installer.
- Bash, internet access, and permission to use `sudo apt-get` if packages are missing. Do not run the entire installer as root.
- Git, curl, tar and xz are installed through apt if absent. The installer uses the distribution's bash-completion, fzf, zoxide and bat packages, and official Starship, eza and ble.sh releases when absent. Releases are not pinned, so versions may change over time.
- A UTF-8 terminal with a Nerd Font for icons. Configure a Tokyo Night palette in your terminal emulator for matching background and ANSI colors; this setup does not change terminal profiles.

## Installation

On Windows, open Ubuntu from the Windows Terminal profile menu or start it from PowerShell:

```powershell
wsl -d Ubuntu
```

Then, inside Ubuntu or another supported Linux environment:

```bash
git clone <repository-url> terminal-setup
cd terminal-setup
bash install.sh --dry-run
bash install.sh
exec bash
```

The dry run reports planned actions without writing files or installing packages. The installer backs up an existing `.bashrc` under `~/.local/state/terminal-setup/` (or `$XDG_STATE_HOME/terminal-setup/`), then adds one marked block. Re-running it refreshes that block. It does not remove existing integrations; disable duplicate Starship, fzf, zoxide or ble.sh initialization manually.

Install **JetBrainsMono Nerd Font Mono** on the machine running the terminal, then select it in the terminal profile. For WSL, install the font in Windows and select it in Windows Terminal under **Settings → Profiles → Ubuntu → Appearance → Font face**. In VS Code set `terminal.integrated.fontFamily` to `JetBrainsMono Nerd Font Mono`. For tmux, set the font in its host terminal and enable an appropriate true-color terminal configuration.

## Available Commands

| Command | Action |
| --- | --- |
| `bash install.sh` | Install missing tools, configure Bash, run doctor |
| `bash install.sh --dry-run` | Show planned actions without changes |
| `bash update.sh` | Refresh project-installed Starship, eza and ble.sh and reapply configuration |
| `bash doctor.sh` | Check tools and prompt configuration |
| `bash uninstall.sh` | Remove the managed block, retaining tools and backups |
| `bash uninstall.sh --restore /path/to/backup` | Restore a specific full Bash backup |
| `bash tests/smoke-test.sh` | Exercise configuration and restoration in a temporary home |
| `bash tests/integration-test.sh` | Exercise installed tools in temporary directories |

Run `git pull` before `update.sh` to update this checkout. Update system packages separately with your package manager. Existing tools that this project did not install are not replaced.

## Aliases and Keybindings

| Alias | Meaning |
| --- | --- |
| `ls`, `ll`, `la` | eza listing, long listing with Git status, all files |
| `lt`, `lt3` | eza directory tree, two or three levels |
| `..`, `...` | Go up one or two directories |
| `gs`, `ga`, `gc`, `gp`, `gl` | Git status, add, commit, push, graph log |
| `cls` | Clear the screen |

fzf provides **Ctrl-R** for history, **Ctrl-T** for files and **Alt-C** for directories. Tab invokes completion; Right accepts a ble.sh suggestion. Actual bindings can be changed by existing shell configuration or the terminal. Use `command ls` to bypass the eza alias; `batcat` remains available on Ubuntu versions that use that executable name.

## Customization

Edit `config/starship.toml`, `config/bash/aliases.sh` or `config/bash/blerc` in this checkout. Alternatively, set `STARSHIP_CONFIG` before the managed block to use your own Starship file. Set `TERMINAL_SETUP_ASCII=1` before the block for the ASCII prompt and icon-free aliases. Set `TERMINAL_SETUP_DISABLE=1` before it to skip project customization in an interactive shell. Restart Bash after changing settings.

bat uses its built-in TwoDark theme by default; set `BAT_THEME` before the block to choose another. Existing `FZF_DEFAULT_OPTS` are respected. `XDG_DATA_HOME` and `XDG_STATE_HOME` control ble.sh and backup locations.

## Repository Structure

```text
install.sh  update.sh  uninstall.sh  doctor.sh
config/bash/{bashrc,aliases.sh,blerc}
config/starship.toml  config/starship-ascii.toml
scripts/{install-tools.sh,configure-shell.sh}
tests/{smoke-test.sh,integration-test.sh}
assets/banner.svg
```

## Troubleshooting

- Run `bash doctor.sh` and inspect errors. Older packages may lack required options; update them using their official installation method.
- If icons are squares, install and select the Nerd Font in the terminal host or enable the ASCII fallback. WSL uses the Windows terminal's font.
- If completion or keybindings conflict, inspect `.bashrc` for duplicate integrations. The [ble.sh fzf integration guide](https://github.com/akinomyoga/blesh-contrib/blob/master/integration/fzf.md) explains ordering.
- If the shell becomes unusable, run `bash --norc` and remove the managed block with `bash uninstall.sh`.
- Herdr, Codex CLI, VS Code and tmux are not installed or modified. Non-interactive shells do not load the setup; interactive hosts may supply their own keybindings or prompt hooks. Use the disable switch if those conflict.
- If you move this checkout, rerun `bash install.sh` from its new location to refresh the path.

## Uninstallation

Run `bash uninstall.sh` to remove only the marked block. Your current `.bashrc` is backed up first. Tools, history and previous backups are retained. To replace the entire current `.bashrc` with a chosen backup, run `bash uninstall.sh --restore /path/to/backup`; this saves a copy of the current file first. Inspect the backups before choosing one, because restoring an old version also restores its old contents.
