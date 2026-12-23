#!/usr/bin/env bash
set -euo pipefail

BRAND="pramod-khalkar-dev-tools"
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
CONFIG_LINK="$CONFIG_HOME/$BRAND"
STATE_DIR="$STATE_HOME/$BRAND"
ASSUME_YES=false
PURGE=false
ICON_FAIL="✗"
ICON_OK="✓"
ICON_REMOVE="−"
ICON_WARN="⚠"

usage() {
  cat <<EOF
Usage:
  ./uninstall.sh [options]

Options:
  --purge                Remove ownership-marked setup directories and state
  --yes                  Skip the purge confirmation prompt
  --help                 Show this help

Default behavior:
  Remove repository-managed links, bin command links, and shell blocks.
  System packages, existing Oh My Zsh/TPM directories, state, and backups
  are preserved.

Examples:
  ./uninstall.sh
  ./uninstall.sh --purge
EOF
}

say() { printf '%s\n' "$*"; }
die() { printf '%s Error: %s\n' "$ICON_FAIL" "$*" >&2; exit 1; }

remove_managed_link() {
  local destination="$1"
  local source="$2"
  if [[ -L "$destination" && "$(readlink "$destination")" == "$source" ]]; then
    rm "$destination"
    say "$ICON_REMOVE $destination"
  fi
}

uninstall() {
  if [[ -f "$HOME/.zshrc" ]]; then
    sed -i.bak "/# BEGIN $BRAND/,/# END $BRAND/d" "$HOME/.zshrc"
  fi
  if [[ -f "$HOME/.zprofile" ]]; then
    sed -i.bak "/# BEGIN $BRAND/,/# END $BRAND/d" "$HOME/.zprofile"
  fi
  remove_managed_link "$HOME/.vimrc" "$ROOT/vim/.vimrc"
  remove_managed_link "$HOME/.ideavimrc" "$ROOT/vim/.ideavimrc"
  remove_managed_link "$HOME/.tmux.conf" "$ROOT/tmux/.tmux.conf"
  local command_file
  for command_file in "$ROOT"/bin/*; do
    [[ -f "$command_file" ]] || continue
    remove_managed_link "$HOME/.local/bin/$(basename "$command_file")" "$command_file"
  done
  remove_managed_link "$CONFIG_LINK" "$ROOT"
  say "$ICON_OK Repository-managed configuration removed. Installed packages were not removed."

  if [[ "$PURGE" == true ]]; then
    if [[ "$ASSUME_YES" == false ]]; then
      read -r -p "Remove ownership-marked setup directories and installer state/backups? [y/N] " answer
      [[ "$answer" =~ ^[Yy]$ ]] || { say "$ICON_WARN Purge cancelled."; return 0; }
    fi
    [[ -f "$STATE_DIR/created-oh-my-zsh" ]] && rm -rf "$HOME/.oh-my-zsh"
    [[ -f "$STATE_DIR/created-tpm" ]] && rm -rf "$HOME/.tmux/plugins/tpm"
    rm -rf "$STATE_DIR"
    say "$ICON_OK Purged ownership-marked directories and installer state/backups."
    say "$ICON_OK System packages were preserved."
  fi
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --help|-h) usage; exit 0 ;;
      --purge) PURGE=true ;;
      --yes) ASSUME_YES=true ;;
      *) die "Unknown option: $1" ;;
    esac
    shift
  done
}

parse_args "$@"
uninstall
