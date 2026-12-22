# Copilot instructions for `pramod-khalkar-dev-tools`

## Repository purpose

This repository packages the author's command-line development environment for
macOS, Ubuntu, and Ubuntu under WSL. The active setup manages Zsh, Vim, Tmux,
fzf, ripgrep, custom commands, and optional Java. The previous repository
layout under `backup/` is an archive and is not an installer input.

## Build, test, and lint commands

There is no application build system or package manager project in this
repository. Do not install packages just to run checks.

Run shell syntax checks:

```bash
bash -n install.sh
bash -n uninstall.sh
bash -n lib/validation.sh
bash -n scripts/dev-environment-test-shell.sh
zsh -n shell/zshrc
zsh -n shell/zprofile
zsh -n shell/plugins.zsh
zsh -n shell/aliases.zsh
zsh -n shell/functions.zsh
zsh -n shell/optional/java.zsh
```

Run ShellCheck when available:

```bash
shellcheck install.sh uninstall.sh lib/*.sh
```

Run the Bats test file:

```bash
bats tests/installer.bats
```

Run one Bats test:

```bash
bats tests/installer.bats -f "installer help is available"
bats tests/installer.bats -f "installer rejects unsupported future features"
```

For an isolated Ubuntu/WSL-style check, use the disposable Docker shell:

```bash
./scripts/dev-environment-test-shell.sh
```

Inside the container, prefer `./install.sh --dry-run --yes` before any real
installation, then use `./install.sh --yes`, `./install.sh doctor`,
`./install.sh status`, and `./install.sh uninstall` to exercise the lifecycle.
Run the installation twice when checking idempotency; the second run must not
duplicate managed shell blocks or create unnecessary backups.

The installer supports a non-destructive preview:

```bash
./install.sh --dry-run --yes
```

Do not run a real installation, package-manager command, or shell configuration
deployment during ordinary code inspection. Prefer syntax checks, Bats tests,
and dry-run or isolated-home testing.

## Architecture

`install.sh` is the current orchestration point. It:

1. Detects macOS or Ubuntu-based Linux, including WSL.
2. Installs core packages from `packages/Brewfile` or
   `packages/ubuntu-packages.txt`.
3. Installs Oh My Zsh and the configured Zsh plugins.
4. Installs TPM and the Tmux plugins declared by `tmux/.tmux.conf`.
5. Optionally installs Java with `--with-java` and `--java-version`.
6. Creates the branded configuration symlink and links Vim, IdeaVim, Tmux,
   and executable custom commands.
7. Adds one marked source block to existing `.zshrc` and `.zprofile` files.
8. Records state and backups under
   `~/.local/state/pramod-khalkar-dev-tools`.
9. Runs the `doctor` verification flow after installation.

The stable configuration path is:

```text
~/.config/pramod-khalkar-dev-tools
```

It points to the checked-out repository. The shell entry point loads
`shell/plugins.zsh`, `shell/aliases.zsh`, `shell/functions.zsh`, and optional
feature files from `shell/optional/`.

Vim continues to own its plugin lifecycle: `vim/.vimrc` bootstraps vim-plug
and installs its declared Vim plugins. Do not move Vim plugin management into
the main installer unless the project design is intentionally changed.

Tmux continues to use TPM. Its prefix is `Ctrl-a`; plugin declarations and
clipboard fallback behavior live in `tmux/.tmux.conf`.

`lib/validation.sh` contains command-check helpers used by the installer
verification flow. `scripts/dev-environment-test-shell.sh` builds the
repository's `Dockerfile` and mounts the checkout into an Ubuntu 24.04
container; it is the supported disposable integration environment.

## Key repository conventions

- Keep the root `.gitignore` at the repository root.
- Treat `backup/` as read-only historical material; active changes belong in
  the new top-level structure and `docs/`.
- Bump `VERSION` and update `CHANGELOG.md` for setup behavior changes.
- Keep user configuration safe: back up existing files before replacing links
  or appending managed shell blocks.
- Make installation idempotent. Re-running it must not duplicate shell blocks
  or unnecessarily replace already-correct links.
- Optional shell aliases and functions must check command/path availability at
  shell-load time. A tool installed manually later should become available
  after `source ~/.zshrc`.
- Missing optional tools should produce warnings or skip their aliases; they
  must not make core installation fail.
- Unsupported future feature flags must fail explicitly rather than silently
  succeeding.
- Keep platform-specific package choices in the package manifests or the
  platform branches of `install.sh`; do not assume macOS paths on Ubuntu/WSL.
- Preserve the macOS `pbcopy` Tmux behavior while retaining the configured
  fallback for systems without `pbcopy`.
- Keep shell aliases and functions conditional on command availability, and
  preserve user-defined aliases by using the existing guarded-alias pattern.
- Keep Maven helpers in `shell/functions.zsh` using `./mvnw` when present and
  falling back to `mvn`; do not make Maven a required installer dependency.
- Add user-facing setup behavior to the relevant file under `docs/` and link
  it from the root `README.md`.
- Keep the branding exactly as `pramod-khalkar-dev-tools` in installer output,
  state paths, and documentation.
