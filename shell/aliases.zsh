_define_alias_if_missing() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: _define_alias_if_missing NAME VALUE"
      echo "Defines an alias only when the user has not already defined it."
      return 0
      ;;
  esac

  local name="${1:-}"
  local value="${2:-}"
  [[ -n "$name" ]] || return 1
  (( $+aliases[$name] )) || alias "$name=$value"
}

_define_alias_if_missing shellconfig 'vi ~/.zshrc'
_define_alias_if_missing vimconfig 'vi ~/.vimrc'
_define_alias_if_missing tmuxconfig 'vi ~/.tmux.conf'
_define_alias_if_missing reload 'source ~/.zshrc'
_define_alias_if_missing gs 'git status'
_define_alias_if_missing g 'git'
_define_alias_if_missing gc 'git commit -m'
_define_alias_if_missing gcd 'git checkout develop'
_define_alias_if_missing gcm 'git checkout master'
_define_alias_if_missing c 'clear'
_define_alias_if_missing ls 'ls -a'

# Open files or directories with the platform's native file manager.
# WSL prefers Explorer; macOS and Linux use their standard openers.
if (( $+commands[explorer.exe] )); then
  _define_alias_if_missing exp 'explorer.exe'
elif [[ "$OSTYPE" == darwin* ]] && (( $+commands[open] )); then
  _define_alias_if_missing exp 'open'
elif (( $+commands[xdg-open] )); then
  _define_alias_if_missing exp 'xdg-open'
fi

# Provide macOS-compatible clipboard command names across supported platforms.
# Prefer native tools, then WSL/Wayland/X11 clipboard implementations.
if (( $+commands[pbcopy] )) && (( $+commands[pbpaste] )); then
  :
elif (( $+commands[clip.exe] )) && (( $+commands[powershell.exe] )); then
  _define_alias_if_missing pbcopy 'clip.exe'
  _define_alias_if_missing pbpaste 'powershell.exe -NoProfile -Command Get-Clipboard'
elif (( $+commands[wl-copy] )) && (( $+commands[wl-paste] )); then
  _define_alias_if_missing pbcopy 'wl-copy'
  _define_alias_if_missing pbpaste 'wl-paste'
elif (( $+commands[xclip] )); then
  _define_alias_if_missing pbcopy 'xclip -selection clipboard'
  _define_alias_if_missing pbpaste 'xclip -selection clipboard -o'
elif (( $+commands[xsel] )); then
  _define_alias_if_missing pbcopy 'xsel --clipboard --input'
  _define_alias_if_missing pbpaste 'xsel --clipboard --output'
fi

if (( $+commands[copilot] )); then
  _define_alias_if_missing co 'copilot'
fi

if (( $+commands[docker] )); then
  _define_alias_if_missing d 'docker'
  _define_alias_if_missing dc 'docker compose'
  _define_alias_if_missing dml 'docker image ls'
  _define_alias_if_missing dcl 'docker container ls'
  _define_alias_if_missing dclg 'docker compose logs'
  _define_alias_if_missing dcps 'docker compose ps'
  _define_alias_if_missing ds 'docker ps'
  _define_alias_if_missing dp 'docker pull'
fi

if (( $+commands[podman] )); then
  _define_alias_if_missing pml 'podman image ls'
  _define_alias_if_missing pcl 'podman container ls'
  _define_alias_if_missing pmi 'podman image inspect'
  _define_alias_if_missing pci 'podman container inspect'
  _define_alias_if_missing pnl 'podman network ls'
  _define_alias_if_missing pni 'podman network inspect'
fi

if (( $+commands[kubectl] )); then
  _define_alias_if_missing k 'kubectl'
  _define_alias_if_missing klist 'kubectl config get-contexts'
fi

if (( $+commands[az] )); then
  _define_alias_if_missing azl 'az login'
fi
