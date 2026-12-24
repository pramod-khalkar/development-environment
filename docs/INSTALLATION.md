# Installation

Supported systems are macOS, Ubuntu, and Ubuntu under WSL. The installer
requires Bash, network access, and permission to install packages. Git and
curl are needed to obtain the repository and can be bootstrapped with the
platform package manager if they are missing.

## Basic setup

```bash
./install.sh
```

The installer supports macOS, Ubuntu, and Ubuntu under WSL. It installs Git,
Zsh, Oh My Zsh, Zsh plugins, Vim, Tmux, TPM, fzf, ripgrep, Python 3, jq, and the repository
custom commands.
Oh My Zsh's built-in `web-search` plugin is also enabled; it is included with
Oh My Zsh and does not require a separate package installation.

Core packages are installed on every normal installation. `--minimal` is
reserved for compatibility and does not enable optional features.

## Optional Java

```bash
./install.sh --with-java --java-version 21
```

macOS uses the Homebrew Temurin cask. Ubuntu uses the matching OpenJDK apt
package. `--java-version VERSION` also enables Java installation, so
`./install.sh --java-version 25` is equivalent to selecting Java and version
25. If the requested Ubuntu package is not available in the configured apt
repositories, installation stops with an explicit error.

The installer bootstraps Homebrew on macOS when it is missing. Ubuntu/WSL
requires `apt-get` and `sudo` unless the installer is run as root; missing
package-manager prerequisites are reported before installation starts.

`JAVA_HOME` is configured by `shell/optional/java.zsh` for new Zsh sessions and
after `source ~/.zshrc`. Installing or updating to another version does not
remove older JDKs; the persisted selected version determines `JAVA_HOME`.

## Latest fzf

The default installation uses the platform package manager's fzf version. To
install the latest upstream release explicitly:

```bash
./install.sh --with-latest-fzf
```

On Ubuntu/WSL, the installer detects `x86_64` as `amd64` and `aarch64` or
`arm64` as `arm64`, downloads the matching official release, verifies its
SHA-256 digest, and installs it at `/usr/local/bin/fzf`. On macOS, the option
upgrades fzf through Homebrew. The selection is persisted for later updates.

## Optional cloud tools

```bash
./install.sh --with-cloud-tools
```

This installs `kubectl` and Azure CLI. macOS uses Homebrew. Ubuntu and WSL use
the latest stable `kubectl` binary and Microsoft's Azure CLI installer.
Once selected, the feature is recorded in installer state and retained by
later install or update runs.

## Preview and verification

```bash
./install.sh --dry-run
./install.sh doctor
./install.sh status
```

The installer backs up files before changing them and prints a summary of
packages, links, backups, version, and verification results.

Interactive installation asks whether Zsh should become the default login
shell. For explicit non-interactive setup, use `--set-default-shell`; using
`--yes` alone leaves the current default shell unchanged. After a successful
interactive shell change, the installer starts `zsh -l` so the current
terminal loads the updated configuration.

If `chsh` cannot authenticate, the installation continues and reports the
failure. On Ubuntu, the installer may retry the explicitly requested account
change through `sudo` and verifies the account database before starting Zsh.
A passwordless test container can therefore test this path when `sudo` is
available; package installation and doctor verification are independent of it.

## Unsupported feature flags

`--with-containers` is reserved for a future release and fails clearly rather
than silently skipping installation.
