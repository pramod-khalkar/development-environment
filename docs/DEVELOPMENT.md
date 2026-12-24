# Development guide

This document is for contributors and maintainers. End-user installation
instructions are in the root [`README.md`](../README.md); operational testing
is documented in [`TESTING.md`](TESTING.md).

## Repository layout

```text
install.sh              Main installer and maintenance commands
uninstall.sh            Standalone uninstall command
VERSION                 Current setup release
CHANGELOG.md            Release history
packages/               Platform package manifests
shell/                  Zsh configuration, aliases, and functions
vim/                    Vim and IdeaVim configuration
tmux/                   Tmux configuration
bin/                    Executable commands
lib/                    Installer support modules
tests/                  Bats installer tests
scripts/                Disposable test helpers
docs/                   Detailed documentation
```

Keep active changes in the top-level structure. `backup/` is historical
material and is not an installer input.

## Adding a required tool

1. Add the macOS package to `packages/Brewfile`.
2. Add the Ubuntu package to `packages/ubuntu-packages.txt`.
3. Add verification to `install.sh doctor`.
4. Update the user-facing tool list in `README.md`.
5. Add focused installer coverage.

## Adding an optional feature

1. Add a dedicated installer flag.
2. Keep platform-specific installation in the relevant installer branch.
3. Store selected feature state under
   `~/.local/state/pramod-khalkar-dev-tools/`.
4. Make aliases and functions conditional on command or path availability.
5. Document installation, platform behavior, and doctor output.

Unsupported feature flags must fail explicitly.

## Shell and plugin conventions

- Shared aliases belong in `shell/aliases.zsh`.
- Shared functions belong in `shell/functions.zsh`.
- Plugin loading belongs in `shell/plugins.zsh`.
- PATH and environment setup belongs in `shell/zprofile`.
- Vim plugin lifecycle remains in `vim/.vimrc` through vim-plug.
- Tmux plugin lifecycle remains in `tmux/.tmux.conf` through TPM.
- Do not add machine-specific paths without platform or availability checks.

## Installer invariants

- Back up existing user files before changes.
- Keep installation idempotent.
- Never duplicate managed shell blocks.
- Do not make optional tools required.
- Preserve user-defined aliases.
- Keep rollback from removing system packages.

## Releasing

For setup behavior changes:

1. Bump `VERSION`.
2. Update `CHANGELOG.md`.
3. Update affected documentation.
4. Add focused Bats coverage.
5. Run syntax checks, tests, and a dry run.

See [`TESTING.md`](TESTING.md) for the supported validation commands.
