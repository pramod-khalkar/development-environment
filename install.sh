#!/usr/bin/env bash
set -Eeuo pipefail

# Public dependency clones must never hang waiting for interactive credentials.
export GIT_TERMINAL_PROMPT=0

BRAND="pramod-khalkar-dev-tools"
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(<"$ROOT/VERSION")"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
CONFIG_LINK="$CONFIG_HOME/$BRAND"
STATE_DIR="$STATE_HOME/$BRAND"
BACKUP_DIR=""
DRY_RUN=false
ASSUME_YES=false
WITH_JAVA=false
JAVA_VERSION=21
PURGE=false
COMMAND="install"

usage_install() {
  cat <<EOF
Usage:
  ./install.sh [options]
  ./install.sh status|doctor|update|rollback

Core options:
  --minimal              Install required tools only
  --dry-run              Show changes without modifying the machine
  --yes                  Skip confirmation prompts
  --help                 Show this help

Optional features:
  --with-java            Install and configure a Java SDK
  --java-version VERSION Select the Java version (default: 21)

Maintenance:
  status                 Show installed version and managed paths
  doctor                 Verify required and optional tools
  update                 Re-run installation safely
  rollback               Restore the most recent backup
EOF
}

usage_uninstall() {
  cat <<EOF
Usage:
  ./install.sh uninstall [options]
  ./uninstall.sh [options]

Options:
  --purge                Remove ownership-marked setup directories and state
  --yes                  Skip the purge confirmation prompt
  --help                 Show this help

Default behavior:
  Remove repository-managed links, custom-command links, and shell blocks.
  System packages, existing Oh My Zsh/TPM directories, state, and backups
  are preserved.

Examples:
  ./uninstall.sh
  ./uninstall.sh --purge
EOF
}

usage() {
  if [[ "$COMMAND" == uninstall ]]; then
    usage_uninstall
  else
    usage_install
  fi
}

say() { printf '%s\n' "$*"; }
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

banner() {
  local width=72
  local credit="by Pramod Khalkar"
  local i line left right
  local -a d=('#### ' '#   #' '#   #' '#   #' '#### ')
  local -a e=('#####' '#    ' '#### ' '#    ' '#####')
  local -a v=('#   #' '#   #' '#   #' ' # # ' '  #  ')
  local -a t=('#####' '  #  ' '  #  ' '  #  ' '  #  ')
  local -a o=(' ### ' '#   #' '#   #' '#   #' ' ### ')
  local -a l=('#    ' '#    ' '#    ' '#    ' '#####')
  local -a s=(' ####' '#    ' ' ### ' '    #' '#### ')

  printf '+%*s+\n' "$width" '' | tr ' ' '-'
  printf '|%*s|\n' "$width" ''
  for i in {0..4}; do
    printf -v line '%s   %s   %s       %s   %s   %s   %s   %s' \
      "${d[i]}" "${e[i]}" "${v[i]}" "${t[i]}" \
      "${o[i]}" "${o[i]}" "${l[i]}" "${s[i]}"
    left=$(( (width - ${#line}) / 2 ))
    right=$(( width - left - ${#line} ))
    printf '|%*s%s%*s|\n' "$left" '' "$line" "$right" ''
  done
  printf '|%*s|\n' "$width" ''
  printf '|%*s%s%*s|\n' "$((width - 3 - ${#credit}))" '' "$credit" 3 ''
  printf '|%*s|\n' "$width" ''
  printf '+%*s+\n' "$width" '' | tr ' ' '-'
}

installation_plan() {
  local package_manager="apt"
  [[ "$PLATFORM" == macos ]] && package_manager="Homebrew"
  cat <<EOF

+----------------------------------------------------------------+
| Installation plan                                             |
+----------------------------------------------------------------+
| Platform:        $PLATFORM
| Package manager: $package_manager
|                                                                |
| Core tools:                                                   |
|   Git, Zsh, Vim, Tmux, fzf, ripgrep                          |
|                                                                |
| Shell setup:                                                   |
|   Oh My Zsh                                                    |
|   zsh-autosuggestions, zsh-syntax-highlighting, zsh-autopair  |
|                                                                |
| Tmux setup:                                                    |
|   TPM, vim-tmux-navigator, tmux-themepack                     |
|   tmux-resurrect, tmux-continuum                              |
|                                                                |
| Repository setup:                                             |
|   Managed Zsh files, Vim/Tmux links, custom commands           |
EOF
  if [[ "$WITH_JAVA" == true ]]; then
    printf '| Optional feature: Java SDK version %-27s|\n' "$JAVA_VERSION"
  else
    printf '| Optional features: none selected                           |\n'
  fi
  cat <<'EOF'
|                                                                |
| Existing tools will be reused; only missing components         |
| will be installed.                                            |
+----------------------------------------------------------------+
EOF
}

run() {
  if [[ "$DRY_RUN" == true ]]; then
    printf '+'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

backup_path() {
  local path="$1"
  [[ -e "$path" || -L "$path" ]] || return 0
  [[ -n "$BACKUP_DIR" ]] || return 0
  local relative="${path#/}"
  local destination="$BACKUP_DIR/$relative"
  if [[ "$DRY_RUN" == true ]]; then
    say "[BACKUP] $path -> $destination"
    return 0
  fi
  run mkdir -p "$(dirname "$destination")"
  run cp -a "$path" "$destination"
  printf '%s\t%s\n' "$path" "$destination" >> "$BACKUP_DIR/manifest"
}

create_backup() {
  BACKUP_DIR="$STATE_DIR/backups/$(date +%Y%m%d-%H%M%S)"
  run mkdir -p "$BACKUP_DIR"
  if [[ "$DRY_RUN" == false ]]; then
    say "Backup directory: $BACKUP_DIR"
  fi
}

detect_platform() {
  case "$(uname -s)" in
    Darwin) PLATFORM="macos" ;;
    Linux)
      [[ -r /etc/os-release ]] || die "Cannot identify the Linux distribution"
      # shellcheck disable=SC1091
      source /etc/os-release
      if [[ "${ID:-}" == ubuntu || "${ID_LIKE:-}" == *ubuntu* ]]; then
        PLATFORM="ubuntu"
      else
        die "Only Ubuntu-based Linux is supported"
      fi
      ;;
    *) die "Unsupported operating system: $(uname -s)" ;;
  esac
  say "Platform: $PLATFORM"
}

install_macos_packages() {
  if ! command -v brew >/dev/null 2>&1; then
    say "[ADD] Homebrew"
    if [[ "$DRY_RUN" == true ]]; then
      say "+ Homebrew installer would be downloaded from brew.sh"
    else
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi
  say "[CHECK] Homebrew packages"
  run brew bundle --file="$ROOT/packages/Brewfile"
  if [[ "$WITH_JAVA" == true ]]; then
    say "[CHECK] Java SDK Temurin $JAVA_VERSION"
    run brew install --cask "temurin@$JAVA_VERSION"
  fi
}

install_ubuntu_packages() {
  say "[CHECK] Ubuntu packages"
  run sudo apt-get update
  local package
  while IFS= read -r package; do
    [[ -z "$package" || "$package" == \#* ]] && continue
    run sudo apt-get install -y "$package"
  done < "$ROOT/packages/ubuntu-packages.txt"
  if [[ "$WITH_JAVA" == true ]]; then
    say "[CHECK] Java SDK OpenJDK $JAVA_VERSION"
    run sudo apt-get install -y "openjdk-${JAVA_VERSION}-jdk"
  fi
}

clone_if_missing() {
  local repository="$1"
  local destination="$2"
  if [[ -d "$destination" ]]; then
    say "[OK] $destination"
  else
    say "[ADD] $destination"
    if [[ "$DRY_RUN" == true ]]; then
      run git clone --depth=1 "$repository" "$destination"
    else
      if ! git clone --depth=1 "$repository" "$destination"; then
        die "Could not clone $repository. Check internet access, proxy settings, and GitHub access."
      fi
    fi
  fi
}

install_shell_dependencies() {
  if [[ ! -d "$HOME/.oh-my-zsh" && "$DRY_RUN" == false ]]; then
    : > "$STATE_DIR/created-oh-my-zsh"
  fi
  clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git "$custom/plugins/zsh-autosuggestions"
  clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git "$custom/plugins/zsh-syntax-highlighting"
  clone_if_missing https://github.com/hlissner/zsh-autopair.git "$custom/plugins/zsh-autopair"
}

install_tmux_dependencies() {
  if [[ ! -d "$HOME/.tmux/plugins/tpm" && "$DRY_RUN" == false ]]; then
    : > "$STATE_DIR/created-tpm"
  fi
  clone_if_missing https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  if [[ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]]; then
    run "$HOME/.tmux/plugins/tpm/bin/install_plugins"
  fi
}

link_file() {
  local source="$1"
  local destination="$2"
  run mkdir -p "$(dirname "$destination")"
  if [[ -L "$destination" && "$(readlink "$destination")" == "$source" ]]; then
    say "[OK] $destination"
    return
  fi
  backup_path "$destination"
  run rm -rf "$destination"
  run ln -s "$source" "$destination"
  say "[LINK] $destination -> $source"
}

ensure_source_block() {
  local file="$1"
  local source_file="$2"
  local marker="# BEGIN $BRAND"
  run mkdir -p "$(dirname "$file")"
  if [[ ! -e "$file" ]]; then
    run touch "$file"
  fi
  if grep -Fq "$marker" "$file" 2>/dev/null; then
    say "[OK] managed block in $file"
    return
  fi
  backup_path "$file"
  if [[ "$DRY_RUN" == true ]]; then
    say "[ADD] managed block in $file"
    return
  fi
  cat >> "$file" <<EOF

$marker
if [[ -r "$source_file" ]]; then
  source "$source_file"
fi
# END $BRAND
EOF
  say "[ADD] managed block in $file"
}

install_configuration() {
  run mkdir -p "$CONFIG_HOME" "$STATE_DIR" "$HOME/.local/bin"
  if [[ -e "$CONFIG_LINK" || -L "$CONFIG_LINK" ]]; then
    if [[ -L "$CONFIG_LINK" && "$(readlink "$CONFIG_LINK")" == "$ROOT" ]]; then
      say "[OK] $CONFIG_LINK"
    else
      backup_path "$CONFIG_LINK"
      run rm -rf "$CONFIG_LINK"
      run ln -s "$ROOT" "$CONFIG_LINK"
    fi
  else
    run ln -s "$ROOT" "$CONFIG_LINK"
    say "[LINK] $CONFIG_LINK -> $ROOT"
  fi

  ensure_source_block "$HOME/.zshrc" "$CONFIG_LINK/shell/zshrc"
  ensure_source_block "$HOME/.zprofile" "$CONFIG_LINK/shell/zprofile"
  link_file "$ROOT/vim/.vimrc" "$HOME/.vimrc"
  link_file "$ROOT/vim/.ideavimrc" "$HOME/.ideavimrc"
  link_file "$ROOT/tmux/.tmux.conf" "$HOME/.tmux.conf"

  local command_file
  for command_file in "$ROOT"/bin/*; do
    [[ -f "$command_file" && -x "$command_file" ]] || continue
    link_file "$command_file" "$HOME/.local/bin/$(basename "$command_file")"
  done
}

write_state() {
  [[ "$DRY_RUN" == true ]] && return
  printf '%s\n' "$VERSION" > "$STATE_DIR/installed-version"
  printf '%s\n' "$ROOT" > "$STATE_DIR/repository"
  printf '%s\n' "$PLATFORM" > "$STATE_DIR/platform"
  printf '%s\n' "$WITH_JAVA" > "$STATE_DIR/java-enabled"
  printf 'Completed: %s\nVersion: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$VERSION" > "$STATE_DIR/last-install"
}

doctor() {
  local failures=0
  say "pramod-khalkar-dev-tools verification"
  for command_name in git zsh vim tmux fzf rg; do
    check_command "$command_name" || failures=$((failures + 1))
  done
  if [[ "$WITH_JAVA" == true ]] || { [[ -f "$STATE_DIR/java-enabled" ]] && grep -qx true "$STATE_DIR/java-enabled"; }; then
    check_command java || failures=$((failures + 1))
  else
    check_optional_command java
  fi
  [[ -d "$HOME/.oh-my-zsh" ]] && say "[PASS] Oh My Zsh" || { say "[FAIL] Oh My Zsh"; failures=$((failures + 1)); }
  [[ -d "$HOME/.tmux/plugins/tpm" ]] && say "[PASS] Tmux Plugin Manager" || { say "[FAIL] Tmux Plugin Manager"; failures=$((failures + 1)); }
  [[ -L "$CONFIG_LINK" ]] && say "[PASS] configuration link: $CONFIG_LINK" || { say "[FAIL] configuration link: $CONFIG_LINK"; failures=$((failures + 1)); }
  [[ -f "$HOME/.vimrc" ]] && say "[PASS] ~/.vimrc" || { say "[FAIL] ~/.vimrc"; failures=$((failures + 1)); }
  [[ -f "$HOME/.tmux.conf" ]] && say "[PASS] ~/.tmux.conf" || { say "[FAIL] ~/.tmux.conf"; failures=$((failures + 1)); }
  if command -v zsh >/dev/null 2>&1; then
    zsh -n "$ROOT/shell/zshrc" && say "[PASS] Zsh syntax" || { say "[FAIL] Zsh syntax"; failures=$((failures + 1)); }
  fi
  if (( failures > 0 )); then
    say "Verification failed: $failures required check(s) failed."
    return 1
  fi
  say "Verification completed successfully."
}

status() {
  say "Brand: $BRAND"
  say "Repository: $ROOT"
  if [[ -f "$STATE_DIR/installed-version" ]]; then
    say "Installed version: $(<"$STATE_DIR/installed-version")"
  else
    say "Installed version: not recorded"
  fi
  say "Configuration path: $CONFIG_LINK"
  say "State path: $STATE_DIR"
  [[ -f "$STATE_DIR/last-install" ]] && cat "$STATE_DIR/last-install"
}

rollback() {
  local latest
  latest="$(find "$STATE_DIR/backups" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | tail -n 1)"
  [[ -n "$latest" && -f "$latest/manifest" ]] || die "No backup is available"
  while IFS=$'\t' read -r original backup; do
    [[ -n "$original" && -e "$backup" ]] || continue
    rm -rf "$original"
    mkdir -p "$(dirname "$original")"
    cp -a "$backup" "$original"
    say "[RESTORED] $original"
  done < "$latest/manifest"
  say "Rollback completed from $latest"
}

remove_managed_link() {
  local destination="$1"
  local source="$2"
  if [[ -L "$destination" && "$(readlink "$destination")" == "$source" ]]; then
    rm "$destination"
    say "[REMOVED] $destination"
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
  say "Repository-managed configuration removed. Installed packages were not removed."

  if [[ "$PURGE" == true ]]; then
    if [[ "$ASSUME_YES" == false ]]; then
      read -r -p "Remove ownership-marked setup directories and installer state/backups? [y/N] " answer
      [[ "$answer" =~ ^[Yy]$ ]] || { say "Purge cancelled."; return 0; }
    fi
    [[ -f "$STATE_DIR/created-oh-my-zsh" ]] && rm -rf "$HOME/.oh-my-zsh"
    [[ -f "$STATE_DIR/created-tpm" ]] && rm -rf "$HOME/.tmux/plugins/tpm"
    rm -rf "$STATE_DIR"
    say "Purged ownership-marked directories and installer state/backups."
    say "System packages were preserved."
  fi
}

check_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    printf '[PASS] %s (%s)\n' "$command_name" "$(command -v "$command_name")"
    return 0
  fi
  printf '[FAIL] %s is not available\n' "$command_name"
  return 1
}

check_optional_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    printf '[PASS] optional %s (%s)\n' "$command_name" "$(command -v "$command_name")"
  else
    printf '[WARN] optional %s is not installed\n' "$command_name"
  fi
}

customization_summary() {
  cat <<EOF

Customization locations
  Configuration root:   $CONFIG_LINK
  Aliases:              $CONFIG_LINK/shell/aliases.zsh
  Shell functions:      $CONFIG_LINK/shell/functions.zsh
  Zsh plugins:          $CONFIG_LINK/shell/plugins.zsh
  PATH and environment: $CONFIG_LINK/shell/zprofile
  Optional features:    $CONFIG_LINK/shell/optional/
  Vim and vim-plug:     $CONFIG_LINK/vim/.vimrc
  Vim filetype rules:   $CONFIG_LINK/vim/vim/ftplugin/
  Tmux and TPM:         $CONFIG_LINK/tmux/.tmux.conf
  Executable commands:  $CONFIG_LINK/bin/
  Custom command PATH:  $HOME/.local/bin/

After shell changes, reload the current session with:
  source ~/.zshrc
EOF
}

parse_args() {
  if [[ $# -gt 0 && "$1" != -* ]]; then
    COMMAND="$1"
    shift
  fi
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --help|-h) usage; exit 0 ;;
      --dry-run) DRY_RUN=true ;;
      --yes) ASSUME_YES=true ;;
      --purge)
        [[ "$COMMAND" == uninstall ]] || die "--purge is only valid with uninstall"
        PURGE=true
        ;;
      --minimal) ;;
      --with-java) WITH_JAVA=true ;;
      --java-version)
        [[ $# -gt 1 ]] || die "--java-version requires a value"
        JAVA_VERSION="$2"
        shift
        ;;
      --with-containers|--with-cloud-tools)
        die "$1 is reserved for a future release and is not installed yet"
        ;;
      *) die "Unknown option: $1" ;;
    esac
    shift
  done
}

main() {
  parse_args "$@"
  case "$COMMAND" in
    status) status; return ;;
    doctor) doctor; return ;;
    rollback) rollback; return ;;
    uninstall) uninstall; return ;;
    install|update) ;;
    *) die "Unknown command: $COMMAND" ;;
  esac

  banner
  say "pramod-khalkar-dev-tools"
  detect_platform
  installation_plan
  if [[ "$DRY_RUN" == false && "$ASSUME_YES" == false ]]; then
    read -r -p "Continue with pramod-khalkar-dev-tools installation? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || { say "Installation cancelled."; return 0; }
  fi
  create_backup
  if [[ "$PLATFORM" == macos ]]; then
    install_macos_packages
  else
    install_ubuntu_packages
  fi
  install_shell_dependencies
  install_configuration
  install_tmux_dependencies
  write_state
  say ""
  say "Installation summary"
  say "  Configuration: $CONFIG_LINK"
  say "  State: $STATE_DIR"
  say "  Backup: ${BACKUP_DIR:-not created}"
  if [[ "$DRY_RUN" == false ]]; then
    doctor
  else
    say "Dry run completed; no changes were made."
  fi
  customization_summary
  say "  Version: $VERSION"
}

main "$@"
