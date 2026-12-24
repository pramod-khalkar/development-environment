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

Core packages are installed on every normal installation. `--minimal` is
reserved for compatibility and does not enable optional features.

## Optional Java

```bash
./install.sh --with-java --java-version 21
```

macOS uses the Homebrew Temurin cask. Ubuntu uses the matching OpenJDK apt
package. Java is not installed unless requested.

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
failure. A passwordless test container cannot complete this step; package
installation and doctor verification are independent of it.

## Unsupported feature flags

`--with-containers` is reserved for a future release and fails clearly rather
than silently skipping installation.
