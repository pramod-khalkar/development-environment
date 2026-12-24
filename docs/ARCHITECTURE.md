# Architecture and responsibilities

## Branding and paths

The project is branded `pramod-khalkar-dev-tools`.

- Repository-managed configuration is exposed at
  `~/.config/pramod-khalkar-dev-tools`.
- Installer state and backups are stored at
  `~/.local/state/pramod-khalkar-dev-tools`.
- The root `.gitignore` remains at the repository root.

## Installer responsibilities

`install.sh` detects macOS or Ubuntu/WSL, installs only missing prerequisites,
creates backups, links configuration, installs shell and Tmux dependencies,
and runs verification. Installation is safe to repeat.

Optional features currently implemented are Java and cloud tools
(`kubectl` and Azure CLI). The command parser reserves future feature flags and
fails explicitly when they are not supported.

Core packages are always read from the platform manifest. On Ubuntu, each apt
package is installed independently so apt cannot consume the remaining
manifest entries through standard input.

## Shell behavior

`.zshrc` and `.zprofile` retain user content and receive one marked source
block. Common aliases and functions are loaded from `shell/`. Oh My Zsh's
built-in `web-search` plugin is enabled alongside the repository plugins.
Optional aliases are evaluated at shell startup, so installing a tool later and running
`source ~/.zshrc` activates its aliases automatically.

## Vim and Tmux plugins

Vim continues to use the existing vim-plug bootstrap inside `vim/.vimrc`.
The main installer does not manage Vim plugins.

Tmux continues to use TPM. The installer installs TPM and asks TPM to install
the plugins declared in `tmux/.tmux.conf`.

When a user explicitly selects default-Zsh behavior and `chsh` succeeds, an
interactive installer session is replaced with `zsh -l` so the updated
`.zprofile` and `.zshrc` load immediately. Failed shell changes do not abort
the installation.

## Documentation responsibilities

- `INSTALLATION.md`: first-time setup and supported options.
- `COMMANDS.md`: installer commands, custom commands, aliases, and functions.
- `TMUX.md`: Tmux keybindings, plugins, and session commands.
- `MAINTENANCE.md`: updates, rollback, uninstall, and release versioning.
- `PLATFORM-SUPPORT.md`: macOS, Ubuntu, and WSL boundaries.
- `TESTING.md`: dry-run, syntax, and idempotency checks.
- `TROUBLESHOOTING.md`: operational recovery guidance.
- `DEVELOPMENT.md`: contributor conventions and release workflow.
