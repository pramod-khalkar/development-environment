# Installation

## Basic setup

```bash
./install.sh
```

The installer supports macOS, Ubuntu, and Ubuntu under WSL. It installs Git,
Zsh, Oh My Zsh, Zsh plugins, Vim, Tmux, TPM, fzf, ripgrep, Python 3, jq, and the repository
custom commands.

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

## Unsupported feature flags

`--with-containers` is reserved for a future release and fails clearly rather
than silently skipping installation.
