# Command reference

## Installation

```bash
./install.sh
./install.sh --minimal
./install.sh --dry-run
./install.sh --yes
```

The default installation configures Git, Zsh, Oh My Zsh, supported Zsh
plugins, Vim, Tmux, TPM, fzf, ripgrep, Python 3, jq, and executable custom commands.

## Repository command scripts

Executable scripts in `bin/` are linked to `~/.local/bin/` during installation.
For example:

```text
bin/jsoncheck  ->  ~/.local/bin/jsoncheck
```

Only regular executable files are linked. To add a command, create a file in
`bin/`, make it executable with `chmod +x bin/my-command`, and rerun:

```bash
./install.sh --yes
```

Keep command scripts dependency-light and compatible with macOS, Ubuntu, and
WSL when possible. The installer does not add `bin/` itself to `PATH`; it
manages the links in `~/.local/bin/`, which should already be on the user's
PATH through the managed shell profile.

The repository includes `receive-file`, which starts a temporary local
HTTP upload server on port `8001` and saves received files to
`~/Downloads/From Android/`:

```bash
receive-file
```

Use it only between trusted devices on a private Wi-Fi network. The server has
no password and uses unencrypted HTTP; stop it with `Ctrl+C` after transferring
the file.

## Optional features

Java is an implemented optional feature:

```bash
./install.sh --with-java
./install.sh --with-java --java-version 21
```

Cloud tools can be installed together:

```bash
./install.sh --with-cloud-tools
```

This installs `kubectl` and Azure CLI. macOS uses Homebrew. Ubuntu and WSL use
the latest stable `kubectl` binary and Microsoft's Azure CLI installer.
`--with-containers` remains unsupported and fails explicitly.

## Maintenance

```bash
./install.sh status
./install.sh doctor
./install.sh update
./install.sh rollback
./uninstall.sh
./uninstall.sh --purge
```

- `status` displays the repository, installed version, configuration path,
  state path, and last installation record.
- `doctor` checks required commands, optional Java, managed links, Oh My Zsh,
  TPM, and Zsh syntax.
- `update` repeats the idempotent installation flow.
- `rollback` restores the newest recorded backup.
- `./uninstall.sh` removes repository-managed links and shell source blocks but
  does not remove system packages or user plugin directories.
- `./uninstall.sh --purge` additionally removes ownership-marked Oh My Zsh/TPM
  directories and installer state/backups after confirmation. System packages
  remain installed.

## Shell aliases and functions

Common aliases are defined in `shell/aliases.zsh`. They include Git, shell,
Vim, Tmux, Docker, and Podman shortcuts when their commands are available.
Aliases are created only when the name is not already defined by the user.

Git shortcuts include:

```zsh
gs              # git status
g               # git
gc "message"    # git commit -m "message"
gcd             # git checkout develop
gcm             # git checkout master
```

The cross-platform file-manager shortcut is selected when Zsh starts:

```zsh
exp .             # open the current directory
exp "$HOME"       # open another path
```

It uses `explorer.exe` on WSL, `open` on macOS, and `xdg-open` on Linux.

Clipboard-compatible aliases are also available when a supported clipboard
utility is installed:

```zsh
printf '%s' "hello" | pbcopy
pbpaste
```

These use native `pbcopy`/`pbpaste` on macOS, WSL clipboard commands on WSL,
and Wayland or X11 clipboard utilities on Linux.

Docker shortcuts include:

```zsh
d                   # docker
dc                  # docker compose
dml                 # docker image ls
dcl                 # docker container ls
dclg                # docker compose logs
dcps                # docker compose ps
ds                  # docker ps
dp                  # docker pull
```

Kubernetes and Azure shortcuts are added when their CLIs are installed:

```zsh
k                   # kubectl
klist               # kubectl config get-contexts
azl                 # az login
```

Functions are defined in `shell/functions.zsh`, including:

- `servefilesAt`
- `download`, which changes to the user's Downloads directory
- `copyip`, which detects the local IP on macOS, Linux, and WSL and copies it
  using the available clipboard utility
- `idea`, which opens IntelliJ IDEA through the platform-appropriate command
- `adb`, when Android SDK tools are available through `PATH`, environment
  variables, or a supported SDK location
- `mci`
- `mcc`
- `mc`
- `mcp`
- `mdt`
- Docker helper functions when Docker is available

Docker helpers include:

```zsh
dmi "image-name"   # Open a shell and remove the container after exit
dmb "image-name"   # Build an image
dmd "image-name"   # Remove an image
```

The Maven functions use `./mvnw` when the current project provides it and
otherwise use `mvn` from `PATH`.

All functions support `-h` and `--help`, for example:

```bash
copyip --help
mcp -h
dmi --help
```

Optional aliases are evaluated every time Zsh starts or `.zshrc` is sourced.
Therefore, manually installing a supported tool later and running
`source ~/.zshrc` activates its aliases without rerunning the installer.

## Configuration locations

The installer manages:

```text
~/.zshrc
~/.zprofile
~/.vimrc
~/.ideavimrc
~/.tmux.conf
~/.local/bin/*
```

Existing shell files receive one marked source block. Existing configuration
is backed up before links or managed blocks are changed.

When unset, `EDITOR` and `VISUAL` default to `vim`. Existing editor
preferences are preserved.
