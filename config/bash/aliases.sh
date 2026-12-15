# Use "command ls" to access the system command.
if command -v eza >/dev/null && [[ ${TERMINAL_SETUP_ASCII:-0} == 1 ]]; then
  alias ls='eza --group-directories-first'
  alias ll='eza -lah --git'
  alias la='eza -a'
  alias lt='eza --tree --level=2'
  alias lt3='eza --tree --level=3'
elif command -v eza >/dev/null; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lah --icons=auto --git'
  alias la='eza -a --icons=auto'
  alias lt='eza --tree --level=2 --icons=auto'
  alias lt3='eza --tree --level=3 --icons=auto'
fi
alias ..='cd ..'
alias ...='cd ../..'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'
alias cls='clear'
