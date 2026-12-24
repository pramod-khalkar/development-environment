# Testing

Testing is for contributors and maintainers. Users should use `doctor` to
verify an existing installation.

Run shell syntax checks:

```bash
bash -n install.sh
bash -n uninstall.sh
bash -n lib/validation.sh
bash -n scripts/dev-environment-test-shell.sh
zsh -n shell/zshrc
zsh -n shell/aliases.zsh
zsh -n shell/functions.zsh
zsh -n shell/zprofile
zsh -n shell/plugins.zsh
zsh -n shell/optional/java.zsh
```

Run ShellCheck when available:

```bash
shellcheck install.sh uninstall.sh lib/*.sh
```

The repository does not require a package manager project or dependency
installation for these checks. Do not run a real host installation during
ordinary inspection.

Run the Bats suite:

```bash
bats tests/installer.bats
```

Preview without changing the machine:

```bash
./install.sh --dry-run --yes
```

After installation:

```bash
./install.sh doctor
```

## Disposable Ubuntu test shell

Build and enter the isolated Ubuntu environment:

```bash
./scripts/dev-environment-test-shell.sh
```

The repository is mounted at `/workspace`. Inside the container:

```bash
./install.sh --dry-run --yes
./install.sh --yes
./install.sh update --yes
./install.sh doctor
./install.sh rollback
./uninstall.sh
```

The container uses a temporary home directory and is removed when the shell
exits. This tests the Ubuntu path without changing the host machine.

The installer should be run twice in a disposable environment to verify
idempotency. The second run must not duplicate shell blocks or create
unnecessary backups.

The first normal Ubuntu installation must finish with all core checks passing:
Git, Zsh, Vim, Tmux, fzf, ripgrep, Python 3, and jq. Optional Java, kubectl,
and Azure CLI should be warnings unless their feature flags were selected.

When testing default-shell changes, set a temporary password inside the
disposable container with `sudo passwd tester`. Do not add a test password to
the Dockerfile.

To test password-authenticated `chsh` behavior interactively:

```bash
sudo passwd tester
```

Enter the temporary password twice, then run:

```bash
./install.sh update --set-default-shell
```

When `chsh` prompts for authentication, enter the same temporary password.
After testing, the container can be discarded; the test script removes it
when the shell exits. Never commit a password to the Dockerfile or repository.

## Expected lifecycle

Inside the disposable environment, the normal lifecycle is:

```bash
./install.sh --dry-run --yes
./install.sh --yes
./install.sh update --yes
./install.sh doctor
./install.sh status
./install.sh rollback
./uninstall.sh
```

Do not run real package installation or configuration deployment during
ordinary code inspection; prefer syntax checks, Bats tests, and the isolated
container.
