# Changelog

## 1.0.1

- Renamed `custom-commands/` to `bin/` to clarify that the directory contains
  executable repository commands linked into `~/.local/bin/`.
- Removed unused archive and bootstrap directories.

## 1.0.0 - Initial installer

- Added an idempotent installer for macOS, Ubuntu, and WSL.
- Added Zsh, Vim, Tmux, fzf, ripgrep, and custom-command setup.
- Added optional Java installation.
- Added backups, status, doctor, update, rollback, and uninstall commands.
