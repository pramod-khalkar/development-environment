# Changelog

## 1.0.0 - Initial installer

- Added an idempotent installer for macOS, Ubuntu, and WSL.
- Added Zsh, Vim, Tmux, fzf, ripgrep, and custom-command setup.
- Added optional Java installation.
- Added backups, status, doctor, update, rollback, and uninstall commands.
- Renamed `custom-commands/` to `bin/` for executable repository commands.
- Removed unused archive and bootstrap directories.
- Added the `receive-file` command for trusted local Wi-Fi transfers.
- Added Python 3 as a required dependency and help output for repository commands.
- Added jq as a required JSON-processing command-line tool.
- Added optional `--with-cloud-tools` support for kubectl and Azure CLI.
- Added explicit default-Zsh setup with immediate interactive shell handoff.
- Fixed Ubuntu package installation so apt cannot consume the remaining manifest entries.
- Fixed Ubuntu detection overwriting the repository setup version in summaries and state.
- Made `--java-version` enable Java, persist the selected version, and configure `JAVA_HOME`.
- Made `JAVA_HOME` follow the Java version selected by the latest install or update.
- Refreshed Zsh's command cache so `JAVA_HOME` works immediately after Java installation.
- Added explicit Homebrew, apt, and sudo prerequisite checks before installation.
- Added compatibility handling for Ubuntu fzf versions without `fzf --zsh`.
- Added opt-in latest fzf installation with Linux architecture detection and checksum verification.
- Documented the enabled Oh My Zsh built-in `web-search` plugin.
