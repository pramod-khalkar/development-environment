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

## Preview and verification

```bash
./install.sh --dry-run
./install.sh doctor
./install.sh status
```

The installer backs up files before changing them and prints a summary of
packages, links, backups, version, and verification results.

## Future feature flags

The installer is designed to accept multiple feature flags in future releases.
Containers and cloud tools are not installed by version 1.0.0; requesting
their flags fails clearly rather than silently skipping them.
