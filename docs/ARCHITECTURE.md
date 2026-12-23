# Architecture

## Branding and paths

The project is branded `pramod-khalkar-dev-tools`.

- Repository-managed configuration is exposed at
  `~/.config/pramod-khalkar-dev-tools`.
- Installer state and backups are stored at
  `~/.local/state/pramod-khalkar-dev-tools`.
- The root `.gitignore` remains at the repository root.
- The former repository content is preserved in `backup/` and is archive-only.

## Installer responsibilities

`install.sh` detects macOS or Ubuntu/WSL, installs only missing prerequisites,
creates backups, links configuration, installs shell and Tmux dependencies,
and runs verification. Installation is safe to repeat.

The only optional feature currently implemented is Java. The command parser
reserves future feature flags and fails explicitly when they are not supported.

## Shell behavior

`.zshrc` and `.zprofile` retain user content and receive one marked source
block. Common aliases and functions are loaded from `shell/`. Optional aliases
are evaluated at shell startup, so installing a tool later and running
`source ~/.zshrc` activates its aliases automatically.

## Vim and Tmux plugins

Vim continues to use the existing vim-plug bootstrap inside `vim/.vimrc`.
The main installer does not manage Vim plugins.

Tmux continues to use TPM. The installer installs TPM and asks TPM to install
the plugins declared in `tmux/.tmux.conf`.

## Documentation responsibilities

- `INSTALLATION.md`: first-time setup and supported options.
- `COMMANDS.md`: installer commands, managed files, aliases, and functions.
- `TMUX.md`: Tmux keybindings, plugins, and session commands.
- `MAINTENANCE.md`: updates, rollback, uninstall, and release versioning.
- `PLATFORM-SUPPORT.md`: macOS, Ubuntu, and WSL boundaries.
- `TESTING.md`: dry-run, syntax, and idempotency checks.
- `TROUBLESHOOTING.md`: operational recovery guidance.
