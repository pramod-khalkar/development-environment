# Testing

Run shell syntax checks:

```bash
zsh -n shell/zshrc
zsh -n shell/aliases.zsh
zsh -n shell/functions.zsh
bash -n install.sh
```

Preview without changing the machine:

```bash
./install.sh --dry-run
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
./install.sh uninstall
```

The container uses a temporary home directory and is removed when the shell
exits. This tests the Ubuntu path without changing the host machine.

The installer should be run twice in a disposable environment to verify
idempotency. The second run must not duplicate shell blocks or create
unnecessary backups.
