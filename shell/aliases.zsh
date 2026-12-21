alias shellconfig='vi ~/.zshrc'
alias vimconfig='vi ~/.vimrc'
alias tmuxconfig='vi ~/.tmux.conf'
alias reload='source ~/.zshrc'
alias gs='git status'
alias g='git'
alias gc='git commit -m'
alias c='clear'
alias ls='ls -a'
if (( $+commands[copilot] )); then
  alias co='copilot'
fi

if [[ "$OSTYPE" == darwin* ]] && [[ -d "/Applications/IntelliJ IDEA.app" ]]; then
  alias idea='open -a "IntelliJ IDEA"'
fi

if [[ "$OSTYPE" == darwin* ]] && (( $+commands[ipconfig] )) && (( $+commands[pbcopy] )); then
  alias copyip='ipconfig getifaddr en0 | pbcopy'
fi

if (( $+commands[docker] )); then
  alias d='docker'
  alias dml='docker image ls'
  alias dcl='docker container ls'
  alias dp='docker pull'
fi

if (( $+commands[podman] )); then
  alias pml='podman image ls'
  alias pcl='podman container ls'
  alias pmi='podman image inspect'
  alias pci='podman container inspect'
  alias pnl='podman network ls'
  alias pni='podman network inspect'
fi
