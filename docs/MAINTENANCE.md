# Maintenance and releases

## Updating an installation

Run:

```bash
./install.sh update
```

The installer checks existing prerequisites, installs only missing packages,
updates managed configuration, creates a timestamped backup, records the
installed setup version, and runs verification.

Previously selected Java and cloud-tool features, including the selected Java
version, are loaded from installer state and remain enabled during later
updates.
The latest-fzf selection is also persisted and reused by later updates.

Review `CHANGELOG.md` for release-specific changes.

## Rollback

Restore the most recent configuration backup:

```bash
./install.sh rollback
```

Rollback restores files changed by the installer. It does not uninstall
system packages or remove the current shell's already-loaded aliases and
functions. Start a new shell or run `exec zsh -l` after rollback if needed.

## Uninstall

Safe uninstall removes repository-managed links, custom-command links, and
managed shell blocks:

```bash
./uninstall.sh
```

It preserves system packages, existing Oh My Zsh/TPM directories, installer
state, and backups.

Explicit purge removes only Oh My Zsh and TPM directories whose ownership was
recorded by this installer, plus installer state and backups:

```bash
./uninstall.sh --purge
```

System packages are intentionally preserved.

After uninstall, restart the current shell with `exec zsh -l` so removed
managed aliases and functions are no longer loaded.

## Versioning

The setup release is stored in `VERSION` and follows semantic versioning:

```text
MAJOR.MINOR.PATCH
```

- **MAJOR**: incompatible installer or configuration behavior.
- **MINOR**: new supported tools, features, or commands.
- **PATCH**: fixes that preserve existing behavior.

For setup behavior changes:

1. Bump `VERSION`.
2. Update `CHANGELOG.md`.
3. Update affected documentation.
4. Add focused Bats coverage where behavior changed.
5. Run syntax checks, tests, and a dry run.

The setup version is independent from installed package versions. Homebrew
and apt manage system package versions. Vim plugins remain managed by
`vim/.vimrc` through vim-plug, and Tmux plugins remain managed by
`tmux/.tmux.conf` through TPM.

The installed setup version and backups are stored at:

```text
~/.local/state/pramod-khalkar-dev-tools/
```
