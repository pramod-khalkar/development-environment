export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME=""

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-autopair
  web-search
)

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

configure_fzf() {
  local fzf_key_bindings
  local fzf_completion
  export FZF_COMPLETION_OPTS="${FZF_COMPLETION_OPTS:---height=100%}"

  # Prefer fzf's official combined Zsh integration, including ** completion.
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh 2>/dev/null)
    return
  fi

  for fzf_key_bindings in \
    "${HOMEBREW_PREFIX:-}/opt/fzf/shell/key-bindings.zsh" \
    /opt/homebrew/opt/fzf/shell/key-bindings.zsh \
    /usr/local/opt/fzf/shell/key-bindings.zsh \
    /usr/share/fzf/shell/key-bindings.zsh \
    /usr/share/doc/fzf/examples/key-bindings.zsh; do
    [[ -r "$fzf_key_bindings" ]] && break
    fzf_key_bindings=""
  done

  for fzf_completion in \
    "${HOMEBREW_PREFIX:-}/opt/fzf/shell/completion.zsh" \
    /opt/homebrew/opt/fzf/shell/completion.zsh \
    /usr/local/opt/fzf/shell/completion.zsh \
    /usr/share/fzf/shell/completion.zsh \
    /usr/share/doc/fzf/examples/completion.zsh; do
    [[ -r "$fzf_completion" ]] && break
    fzf_completion=""
  done

  if [[ -n "$fzf_key_bindings" ]]; then
    source "$fzf_key_bindings"
    [[ -n "$fzf_completion" ]] && source "$fzf_completion"
  else
    fzf-history-widget() {
      local selected
      selected="$(fc -rl 1 | fzf --height=40% --layout=reverse --tac --no-sort)" || return
      selected="$(printf '%s\n' "$selected" | sed 's/^[[:space:]]*[0-9*][0-9*]*[[:space:]]*//')"
      LBUFFER="$selected"
      zle redisplay
    }
  fi

  if (( $+functions[fzf-history-widget] )); then
    zle -N fzf-history-widget
    bindkey -M emacs '^R' fzf-history-widget
    bindkey -M viins '^R' fzf-history-widget
    bindkey -M vicmd '^R' fzf-history-widget
  fi
}

rehash 2>/dev/null || true
if (( $+commands[fzf] )); then
  configure_fzf
fi
