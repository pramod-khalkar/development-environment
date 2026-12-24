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
WITH_CLOUD_TOOLS=false
WITH_LATEST_FZF=false
JAVA_VERSION=21
JAVA_VERSION_EXPLICIT=false
SET_DEFAULT_SHELL=false
SHELL_CHANGED=false
COMMAND="install"
ICON_ADD="＋"
ICON_BACKUP="💾"
ICON_CHECK="🔍"
ICON_FAIL="✗"
ICON_LINK="🔗"
ICON_OK="✓"
ICON_WARN="⚠"
ICON_PREVIEW="🧪"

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
  --java-version VERSION Select and install Java (default: 21)
  --with-cloud-tools     Install kubectl and Azure CLI
  --with-latest-fzf      Install the latest upstream fzf release
  --set-default-shell    Make Zsh the default login shell

Maintenance:
  status                 Show installed version and managed paths
  doctor                 Verify required and optional tools
  update                 Re-run installation safely
  rollback               Restore the most recent backup
EOF
}

usage() { usage_install; }

say() { printf '%s\n' "$*"; }
die() { printf '%s Error: %s\n' "$ICON_FAIL" "$*" >&2; exit 1; }

command_version() {
  case "$1" in
    git) git --version 2>/dev/null | awk '{print $3}' ;;
    zsh) zsh --version 2>/dev/null | awk '{print $2}' ;;
    vim) vim --version 2>/dev/null | sed -n '1s/.*Vi IMproved \([^ ]*\).*/\1/p' ;;
    tmux) tmux -V 2>/dev/null | awk '{print $2}' ;;
    fzf) fzf --version 2>/dev/null | awk '{print $1}' ;;
    rg) rg --version 2>/dev/null | awk 'NR == 1 {print $2}' ;;
    python3) python3 --version 2>/dev/null | awk '{print $2}' ;;
    jq) jq --version 2>/dev/null | sed 's/^jq-//' ;;
    kubectl) kubectl version --client --output=json 2>/dev/null | sed -n 's/.*"gitVersion":[[:space:]]*"\([^"]*\)".*/\1/p' ;;
    az) az version --query '"azure-cli"' --output tsv 2>/dev/null ;;
    java) java -version 2>&1 | awk -F '"' 'NR == 1 {print $2}' ;;
  esac
}

tool_status_line() {
  local label="$1"
  local command_name="$2"
  local version
  local status
  if command -v "$command_name" >/dev/null 2>&1; then
    version="$(command_version "$command_name")"
    [[ -n "$version" ]] || version="unknown"
    status="available - installed $version"
  else
    status="missing - package-manager selected version"
  fi
  printf '|%-72s|\n' "  $label: $status"
}

banner() {
  local width=72
  local package_manager="apt"
  local credit="by Pramod Khalkar"
  local i line left right
  local -a d=('#### ' '#   #' '#   #' '#   #' '#### ')
  local -a e=('#####' '#    ' '#### ' '#    ' '#####')
  local -a v=('#   #' '#   #' '#   #' ' # # ' '  #  ')
  local -a t=('#####' '  #  ' '  #  ' '  #  ' '  #  ')
  local -a o=(' ### ' '#   #' '#   #' '#   #' ' ### ')
  local -a l=('#    ' '#    ' '#    ' '#    ' '#####')
  local -a s=(' ####' '#    ' ' ### ' '    #' '#### ')
  [[ "$PLATFORM" == macos ]] && package_manager="Homebrew"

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
  printf '|%-72s|\n' "  Platform: $PLATFORM"
  if [[ "$DRY_RUN" == true ]]; then
    printf '|%-72s|\n' '  DRY RUN: no changes will be made'
  fi
  printf '|%-72s|\n' ''
  printf '|%-72s|\n' '  Installation plan'
  printf '|%-72s|\n' "  Package manager: $package_manager"
  if [[ "$DRY_RUN" == true ]]; then
    printf '|%-72s|\n' '  Available items are marked "available - reuse".'
    printf '|%-72s|\n' '  Missing items are marked "missing - will attempt to add".'
    printf '|%-72s|\n' '  Commands are marked "would run".'
  fi
  printf '|%-72s|\n' ''
  printf '|%-72s|\n' '  Core tools:'
  printf '|%-72s|\n' '    Git, Zsh, Vim, Tmux, fzf, ripgrep, Python 3, jq'
  tool_status_line "Git" git
  tool_status_line "Zsh" zsh
  tool_status_line "Vim" vim
  tool_status_line "Tmux" tmux
  tool_status_line "fzf" fzf
  tool_status_line "ripgrep" rg
  tool_status_line "Python 3" python3
  tool_status_line "jq" jq
  if [[ "$WITH_CLOUD_TOOLS" == true ]]; then
    printf '|%-72s|\n' '  Cloud tools:'
    tool_status_line "kubectl" kubectl
    tool_status_line "Azure CLI" az
  fi
  printf '|%-72s|\n' ''
  printf '|%-72s|\n' '  Shell setup:'
  printf '|%-72s|\n' '    Oh My Zsh'
  printf '|%-72s|\n' '    Oh My Zsh web-search plugin'
  printf '|%-72s|\n' '    zsh-autosuggestions, zsh-syntax-highlighting, zsh-autopair'
  printf '|%-72s|\n' ''
  printf '|%-72s|\n' '  Tmux setup:'
  printf '|%-72s|\n' '    TPM, vim-tmux-navigator, tmux-themepack'
  printf '|%-72s|\n' '    tmux-resurrect, tmux-continuum'
  printf '|%-72s|\n' ''
  printf '|%-72s|\n' '  Repository setup:'
  printf '|%-72s|\n' '    Managed Zsh files, Vim/Tmux links, executable commands'
  if [[ "$WITH_JAVA" == true && "$WITH_CLOUD_TOOLS" == true ]]; then
    printf '|%-72s|\n' '  Optional features: Java SDK, kubectl, and Azure CLI'
  elif [[ "$WITH_JAVA" == true ]]; then
    printf '|%-72s|\n' "  Optional feature: Java SDK version $JAVA_VERSION"
  elif [[ "$WITH_CLOUD_TOOLS" == true ]]; then
    printf '|%-72s|\n' '  Optional feature: kubectl and Azure CLI'
  else
    printf '|%-72s|\n' '  Optional features: none selected'
  fi
  printf '|%-72s|\n' ''
  printf '|%-72s|\n' '  Existing tools will be reused; only missing components'
  printf '|%-72s|\n' '  will be installed.'
  printf '+%*s+\n' "$width" '' | tr ' ' '-'
}

run() {
  if [[ "$DRY_RUN" == true ]]; then
    printf '%s would run:' "$ICON_PREVIEW"
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

load_homebrew_environment() {
  [[ "$(uname -s)" == Darwin ]] || return 0
  local brew_path
  brew_path="$(command -v brew || true)"
  if [[ -z "$brew_path" && -x /opt/homebrew/bin/brew ]]; then
    brew_path="/opt/homebrew/bin/brew"
  elif [[ -z "$brew_path" && -x /usr/local/bin/brew ]]; then
    brew_path="/usr/local/bin/brew"
  fi
  [[ -n "$brew_path" ]] || return 0
  eval "$("$brew_path" shellenv)"
}

backup_path() {
  local path="$1"
  [[ -e "$path" || -L "$path" ]] || return 0
  [[ -n "$BACKUP_DIR" ]] || return 0
  local relative="${path#/}"
  local destination="$BACKUP_DIR/$relative"
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_BACKUP would back up $path -> $destination"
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
    say "$ICON_BACKUP Backup directory: $BACKUP_DIR"
  fi
}

detect_platform() {
  local os_id os_id_like
  case "$(uname -s)" in
    Darwin) PLATFORM="macos" ;;
    Linux)
      [[ -r /etc/os-release ]] || die "Cannot identify the Linux distribution"
      # Read only the fields needed so /etc/os-release cannot overwrite VERSION.
      os_id="$(. /etc/os-release; printf '%s' "${ID:-}")"
      os_id_like="$(. /etc/os-release; printf '%s' "${ID_LIKE:-}")"
      if [[ "$os_id" == ubuntu || "$os_id_like" == *ubuntu* ]]; then
        PLATFORM="ubuntu"
      else
        die "Only Ubuntu-based Linux is supported: $os_id"
      fi
      ;;
    *) die "Unsupported operating system: $(uname -s)" ;;
  esac
}

validate_package_manager() {
  if [[ "$DRY_RUN" == true ]]; then
    return 0
  fi
  if [[ "$PLATFORM" == macos ]]; then
    command -v brew >/dev/null 2>&1 ||
      die "Homebrew is unavailable and could not be initialized"
  else
    command -v apt-get >/dev/null 2>&1 ||
      die "apt-get is required on Ubuntu/WSL but was not found"
    if [[ "$EUID" -ne 0 ]] && ! command -v sudo >/dev/null 2>&1; then
      die "sudo is required for Ubuntu/WSL package installation when not running as root"
    fi
  fi
}

install_macos_packages() {
  if ! command -v brew >/dev/null 2>&1; then
    if [[ "$DRY_RUN" == true ]]; then
      say "$ICON_ADD missing - will attempt to add Homebrew"
    else
      say "$ICON_ADD Homebrew"
    fi
    if [[ "$DRY_RUN" == true ]]; then
      say "  $ICON_CHECK Homebrew installer would be downloaded from brew.sh"
    else
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
  fi
  load_homebrew_environment
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_CHECK will check Homebrew packages (reuse available; attempt to add missing)"
  else
    say "$ICON_CHECK Homebrew packages"
  fi
  run brew bundle --file="$ROOT/packages/Brewfile"
  if [[ "$WITH_JAVA" == true ]]; then
    say "$ICON_CHECK Java SDK Temurin $JAVA_VERSION"
    run brew install --cask "temurin@$JAVA_VERSION"
  fi
}

install_ubuntu_packages() {
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_CHECK will check Ubuntu packages (reuse available; attempt to add missing)"
  else
    say "$ICON_CHECK Ubuntu packages"
  fi
  run sudo apt-get update
  local package
  while IFS= read -r package; do
    [[ -z "$package" || "$package" == \#* ]] && continue
    run sudo apt-get install -y "$package" </dev/null
  done < "$ROOT/packages/ubuntu-packages.txt"
  if [[ "$WITH_JAVA" == true ]]; then
    say "$ICON_CHECK Java SDK OpenJDK $JAVA_VERSION"
    local java_package="openjdk-${JAVA_VERSION}-jdk"
    if [[ "$DRY_RUN" == false ]] && ! apt-cache show "$java_package" >/dev/null 2>&1; then
      die "Java $JAVA_VERSION is not available from the configured Ubuntu repositories"
    fi
    run sudo apt-get install -y "$java_package" </dev/null
  fi
}

install_latest_fzf() {
  [[ "$WITH_LATEST_FZF" == true ]] || return 0
  if [[ "$PLATFORM" == macos ]]; then
    say "$ICON_CHECK Latest fzf through Homebrew"
    run brew upgrade fzf
    return
  fi
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_PREVIEW would detect Linux architecture and install the latest upstream fzf"
    return
  fi

  local architecture version archive checksum expected_checksum temporary_directory
  case "$(uname -m)" in
    x86_64) architecture="amd64" ;;
    aarch64|arm64) architecture="arm64" ;;
    *) die "Unsupported Linux architecture for latest fzf: $(uname -m)" ;;
  esac

  version="$(curl -fsSL https://api.github.com/repos/junegunn/fzf/releases/latest |
    jq -r '.tag_name // empty' | sed 's/^v//')"
  [[ -n "$version" ]] || die "Could not determine the latest fzf release"
  archive="fzf-${version}-linux_${architecture}.tar.gz"
  checksum="$(curl -fsSL https://api.github.com/repos/junegunn/fzf/releases/latest |
    jq -r --arg archive "$archive" '.assets[] | select(.name == $archive) | .digest // empty' |
    sed 's/^sha256://')"
  [[ -n "$checksum" ]] || die "Could not determine the checksum for fzf $version ($architecture)"

  temporary_directory="$(mktemp -d)"
  curl -fsSL -o "$temporary_directory/$archive" \
    "https://github.com/junegunn/fzf/releases/download/v${version}/${archive}" ||
    die "Could not download fzf $version ($architecture)"
  if command -v sha256sum >/dev/null 2>&1; then
    expected_checksum="$(sha256sum "$temporary_directory/$archive" | awk '{print $1}')"
  else
    expected_checksum="$(shasum -a 256 "$temporary_directory/$archive" | awk '{print $1}')"
  fi
  [[ "$expected_checksum" == "$checksum" ]] ||
    die "Checksum verification failed for fzf $version ($architecture)"
  tar -xzf "$temporary_directory/$archive" -C "$temporary_directory" ||
    die "Could not extract fzf $version"
  run sudo install -m 0755 "$temporary_directory/fzf" /usr/local/bin/fzf
  rm -rf "$temporary_directory"
  say "$ICON_OK installed latest upstream fzf $version ($architecture)"
}

ensure_tmux_available() {
  if command -v tmux >/dev/null 2>&1; then
    return 0
  fi
  if [[ "$PLATFORM" == macos ]]; then
    say "$ICON_ADD missing - will attempt to add tmux"
    run brew install tmux
  else
    say "$ICON_ADD missing - will attempt to add tmux"
    run sudo apt-get install -y tmux
  fi
  [[ "$DRY_RUN" == true || -x "$(command -v tmux 2>/dev/null || true)" ]] ||
    die "Tmux is still unavailable after installation"
}

install_kubectl_ubuntu() {
  if command -v kubectl >/dev/null 2>&1; then
    say "$ICON_OK available - reuse kubectl"
    return
  fi
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_ADD missing - will attempt to add kubectl (latest stable binary)"
    return
  fi

  local architecture version temporary_file
  case "$(uname -m)" in
    x86_64) architecture="amd64" ;;
    aarch64|arm64) architecture="arm64" ;;
    *) die "Unsupported Ubuntu architecture for kubectl: $(uname -m)" ;;
  esac
  version="$(curl -fsSL https://dl.k8s.io/release/stable.txt)" ||
    die "Could not determine the latest kubectl version"
  temporary_file="$(mktemp)"
  if ! curl -fsSL -o "$temporary_file" \
    "https://dl.k8s.io/release/$version/bin/linux/$architecture/kubectl"; then
    rm -f "$temporary_file"
    die "Could not download kubectl $version"
  fi
  if ! sudo install -m 0755 "$temporary_file" /usr/local/bin/kubectl; then
    rm -f "$temporary_file"
    die "Could not install kubectl $version"
  fi
  rm -f "$temporary_file"
  say "$ICON_OK installed kubectl $version"
}

install_azure_cli_ubuntu() {
  if command -v az >/dev/null 2>&1; then
    say "$ICON_OK available - reuse Azure CLI"
    return
  fi
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_ADD missing - will attempt to add Azure CLI (Microsoft package source)"
    return
  fi

  local temporary_file
  temporary_file="$(mktemp)"
  if ! curl -fsSL -o "$temporary_file" https://aka.ms/InstallAzureCLIDeb; then
    rm -f "$temporary_file"
    die "Could not download the Azure CLI installer"
  fi
  if ! sudo bash "$temporary_file"; then
    rm -f "$temporary_file"
    die "Could not install Azure CLI"
  fi
  rm -f "$temporary_file"
  say "$ICON_OK installed Azure CLI"
}

install_cloud_tools() {
  [[ "$WITH_CLOUD_TOOLS" == true ]] || return 0
  if [[ "$PLATFORM" == macos ]]; then
    local package command_name
    for package in kubernetes-cli azure-cli; do
      command_name="kubectl"
      [[ "$package" == azure-cli ]] && command_name="az"
      if command -v "$command_name" >/dev/null 2>&1; then
        say "$ICON_OK available - reuse $command_name"
      else
        say "$ICON_ADD missing - will attempt to add $package"
        run brew install "$package"
      fi
    done
  else
    install_kubectl_ubuntu
    install_azure_cli_ubuntu
  fi
}

configure_default_shell() {
  local zsh_path configured_shell current_shell answer user_name
  zsh_path="$(command -v zsh || true)"
  [[ -n "$zsh_path" ]] || { say "$ICON_WARN Zsh is not available; default shell unchanged."; return; }
  user_name="${USER:-$(id -un)}"

  # $SHELL describes the launching environment, not necessarily the account's
  # configured login shell, so query the platform's account database first.
  if [[ "$PLATFORM" == macos ]]; then
    configured_shell="$(dscl . -read "/Users/$user_name" UserShell 2>/dev/null | awk '{print $2}' || true)"
  else
    configured_shell="$(getent passwd "$user_name" 2>/dev/null | awk -F: '{print $7}' || true)"
  fi
  configured_shell="${configured_shell:-${SHELL:-unknown}}"
  current_shell="$(basename "$configured_shell")"
  if [[ "$current_shell" == zsh ]]; then
    say "$ICON_OK Zsh is already the default shell."
    return
  fi
  if [[ "$SET_DEFAULT_SHELL" == false && "$ASSUME_YES" == false ]]; then
    read -r -p "Make Zsh the default login shell? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || {
      say "$ICON_WARN Default shell unchanged ($current_shell). Start Zsh with: exec zsh"
      return
    }
    SET_DEFAULT_SHELL=true
  fi
  if [[ "$SET_DEFAULT_SHELL" == true ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      say "$ICON_PREVIEW would run: chsh -s $zsh_path"
    elif chsh -s "$zsh_path" "$user_name" ||
      { [[ "$PLATFORM" == ubuntu ]] && command -v sudo >/dev/null 2>&1 &&
        sudo chsh -s "$zsh_path" "$user_name"; }; then
      if [[ "$PLATFORM" == macos ]]; then
        configured_shell="$(dscl . -read "/Users/$user_name" UserShell 2>/dev/null | awk '{print $2}' || true)"
      else
        configured_shell="$(getent passwd "$user_name" 2>/dev/null | awk -F: '{print $7}' || true)"
      fi
      if [[ "$configured_shell" == "$zsh_path" ]]; then
        SHELL_CHANGED=true
        say "$ICON_OK Zsh is now the default login shell."
      else
        say "$ICON_FAIL chsh completed but the account still uses $configured_shell"
      fi
    else
      say "$ICON_FAIL Could not change the default shell to Zsh; installation will continue with $current_shell."
      say "  Check your password and shell-change permissions, then run: chsh -s $zsh_path"
    fi
  else
    say "$ICON_WARN Default shell unchanged ($current_shell). Start Zsh with: exec zsh"
  fi
}

clone_if_missing() {
  local repository="$1"
  local destination="$2"
  if [[ -d "$destination" ]]; then
    say "$ICON_OK available - reuse $destination"
  else
    if [[ "$DRY_RUN" == true ]]; then
      say "$ICON_ADD missing - will attempt to add $destination"
    else
      say "$ICON_ADD $destination"
    fi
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
  if ! command -v tmux >/dev/null 2>&1; then
    if [[ "$DRY_RUN" == true ]]; then
      say "$ICON_PREVIEW TPM plugin installation will run after tmux is available"
    else
      die "Cannot install TPM plugins because tmux is unavailable"
    fi
    return
  fi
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
    say "$ICON_OK $destination"
    return
  fi
  backup_path "$destination"
  run rm -rf "$destination"
  run ln -s "$source" "$destination"
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_LINK missing - will attempt to add link $destination -> $source"
  else
    say "$ICON_LINK $destination -> $source"
  fi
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
    say "$ICON_OK managed block in $file"
    return
  fi
  backup_path "$file"
  if [[ "$DRY_RUN" == true ]]; then
    say "$ICON_ADD missing - will attempt to add managed block in $file"
    return
  fi
  cat >> "$file" <<EOF

$marker
if [[ -r "$source_file" ]]; then
  source "$source_file"
fi
# END $BRAND
EOF
  say "$ICON_ADD managed block in $file"
}

install_configuration() {
  run mkdir -p "$CONFIG_HOME" "$STATE_DIR" "$HOME/.local/bin"
  if [[ -e "$CONFIG_LINK" || -L "$CONFIG_LINK" ]]; then
    if [[ -L "$CONFIG_LINK" && "$(readlink "$CONFIG_LINK")" == "$ROOT" ]]; then
      say "$ICON_OK $CONFIG_LINK"
    else
      backup_path "$CONFIG_LINK"
      run rm -rf "$CONFIG_LINK"
      run ln -s "$ROOT" "$CONFIG_LINK"
    fi
  else
    run ln -s "$ROOT" "$CONFIG_LINK"
    if [[ "$DRY_RUN" == true ]]; then
      say "$ICON_LINK missing - will attempt to add link $CONFIG_LINK -> $ROOT"
    else
      say "$ICON_LINK $CONFIG_LINK -> $ROOT"
    fi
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
  printf '%s\n' "$JAVA_VERSION" > "$STATE_DIR/java-version"
  printf '%s\n' "$WITH_CLOUD_TOOLS" > "$STATE_DIR/cloud-tools-enabled"
  printf '%s\n' "$WITH_LATEST_FZF" > "$STATE_DIR/latest-fzf-enabled"
  printf 'Completed: %s\nVersion: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$VERSION" > "$STATE_DIR/last-install"
}

doctor() {
  local failures=0
  say "$ICON_CHECK pramod-khalkar-dev-tools verification"
  for command_name in git zsh vim tmux fzf rg python3 jq; do
    check_command "$command_name" || failures=$((failures + 1))
  done
  if [[ "$WITH_JAVA" == true ]] || { [[ -f "$STATE_DIR/java-enabled" ]] && grep -qx true "$STATE_DIR/java-enabled"; }; then
    check_command java || failures=$((failures + 1))
  else
    check_optional_command java
  fi
  if [[ "$WITH_CLOUD_TOOLS" == true ]] || { [[ -f "$STATE_DIR/cloud-tools-enabled" ]] && grep -qx true "$STATE_DIR/cloud-tools-enabled"; }; then
    check_command kubectl || failures=$((failures + 1))
    check_command az || failures=$((failures + 1))
  else
    check_optional_command kubectl
    check_optional_command az
  fi
  [[ -d "$HOME/.oh-my-zsh" ]] && say "$ICON_OK Oh My Zsh" || { say "$ICON_FAIL Oh My Zsh"; failures=$((failures + 1)); }
  [[ -d "$HOME/.tmux/plugins/tpm" ]] && say "$ICON_OK Tmux Plugin Manager" || { say "$ICON_FAIL Tmux Plugin Manager"; failures=$((failures + 1)); }
  [[ -L "$CONFIG_LINK" ]] && say "$ICON_OK configuration link: $CONFIG_LINK" || { say "$ICON_FAIL configuration link: $CONFIG_LINK"; failures=$((failures + 1)); }
  [[ -f "$HOME/.vimrc" ]] && say "$ICON_OK ~/.vimrc" || { say "$ICON_FAIL ~/.vimrc"; failures=$((failures + 1)); }
  [[ -f "$HOME/.tmux.conf" ]] && say "$ICON_OK ~/.tmux.conf" || { say "$ICON_FAIL ~/.tmux.conf"; failures=$((failures + 1)); }
  if command -v zsh >/dev/null 2>&1; then
    zsh -n "$ROOT/shell/zshrc" && say "$ICON_OK Zsh syntax" || { say "$ICON_FAIL Zsh syntax"; failures=$((failures + 1)); }
  fi
  if (( failures > 0 )); then
    say "$ICON_FAIL Verification failed: $failures required check(s) failed."
    return 1
  fi
  say "$ICON_OK Verification completed successfully."
}

status() {
  say "$BRAND"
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
    say "$ICON_OK Restored $original"
  done < "$latest/manifest"
  say "$ICON_OK Rollback completed from $latest"
}

check_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    local version
    version="$(command_version "$command_name")"
    [[ -n "$version" ]] || version="unknown"
    printf '%s %s %s (%s)\n' "$ICON_OK" "$command_name" "$version" "$(command -v "$command_name")"
    return 0
  fi
  printf '%s %s is not available\n' "$ICON_FAIL" "$command_name"
  return 1
}

check_optional_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    local version
    version="$(command_version "$command_name")"
    [[ -n "$version" ]] || version="unknown"
    printf '%s optional %s %s (%s)\n' "$ICON_OK" "$command_name" "$version" "$(command -v "$command_name")"
  else
    printf '%s optional %s is not installed\n' "$ICON_WARN" "$command_name"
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
      --minimal) ;;
      --with-java) WITH_JAVA=true ;;
      --with-cloud-tools) WITH_CLOUD_TOOLS=true ;;
      --with-latest-fzf) WITH_LATEST_FZF=true ;;
      --set-default-shell) SET_DEFAULT_SHELL=true ;;
      --java-version)
        [[ $# -gt 1 ]] || die "--java-version requires a value"
        JAVA_VERSION="$2"
        JAVA_VERSION_EXPLICIT=true
        WITH_JAVA=true
        shift
        ;;
      --with-containers)
        die "$1 is reserved for a future release and is not installed yet"
        ;;
      *) die "Unknown option: $1" ;;
    esac
    shift
  done
}

load_enabled_features() {
  if [[ -f "$STATE_DIR/java-enabled" ]] && grep -qx true "$STATE_DIR/java-enabled"; then
    WITH_JAVA=true
  fi
  if [[ "$JAVA_VERSION_EXPLICIT" == false && -f "$STATE_DIR/java-version" ]]; then
    JAVA_VERSION="$(<"$STATE_DIR/java-version")"
  fi
  if [[ -f "$STATE_DIR/cloud-tools-enabled" ]] && grep -qx true "$STATE_DIR/cloud-tools-enabled"; then
    WITH_CLOUD_TOOLS=true
  fi
  if [[ -f "$STATE_DIR/latest-fzf-enabled" ]] && grep -qx true "$STATE_DIR/latest-fzf-enabled"; then
    WITH_LATEST_FZF=true
  fi
}

main() {
  parse_args "$@"
  load_enabled_features
  load_homebrew_environment
  case "$COMMAND" in
    status) status; return ;;
    doctor) doctor; return ;;
    rollback) rollback; return ;;
    install|update) ;;
    *) die "Unknown command: $COMMAND" ;;
  esac

  detect_platform
  validate_package_manager
  banner
  if [[ "$DRY_RUN" == false && "$ASSUME_YES" == false ]]; then
    read -r -p "Continue with pramod-khalkar-dev-tools installation? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || { say "$ICON_WARN Installation cancelled."; return 0; }
  fi
  create_backup
  if [[ "$PLATFORM" == macos ]]; then
    install_macos_packages
  else
    install_ubuntu_packages
  fi
  ensure_tmux_available
  install_cloud_tools
  install_latest_fzf
  install_shell_dependencies
  install_configuration
  install_tmux_dependencies
  configure_default_shell
  write_state
  say ""
  say "$ICON_OK Installation summary"
  say "  Configuration: $CONFIG_LINK"
  say "  State: $STATE_DIR"
  say "  Backup: ${BACKUP_DIR:-not created}"
  if [[ "$DRY_RUN" == false ]]; then
    doctor
  else
    say "$ICON_OK Dry run completed; no changes were made."
  fi
  customization_summary
  say "  Version: $VERSION"
  if [[ "$SHELL_CHANGED" == true && "$DRY_RUN" == false && -t 0 && -t 1 ]]; then
    say ""
    say "$ICON_OK Starting Zsh and loading the updated configuration..."
    exec zsh -l
  fi
}

main "$@"
