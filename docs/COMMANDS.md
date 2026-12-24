# Command reference

## Installation

```bash
./install.sh
./install.sh --minimal
./install.sh --dry-run
./install.sh --yes
./install.sh --set-default-shell
./install.sh --with-java --java-version 21
./install.sh --with-cloud-tools
./install.sh --with-latest-fzf
```

The default installation configures Git, Zsh, Oh My Zsh, supported Zsh
plugins, Vim, Tmux, TPM, fzf, ripgrep, Python 3, jq, and executable custom
commands. Java and cloud tools are opt-in.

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

### Included commands

| Command | Usage | Purpose |
| --- | --- | --- |
| `jsoncheck` | `jsoncheck FILE` | Validate a JSON file |
| `receive-file` | `receive-file` | Receive files from a browser over local Wi-Fi |

Both commands support `-h` and `--help`.

`jsoncheck` exits successfully and prints `valid JSON` for valid input. Missing
or invalid files produce an error and a non-zero exit status.

`receive-file` starts a temporary local HTTP upload server on port `8001` and
saves any file up to 1 GB under `~/Downloads/From Android/`:

```bash
receive-file
```

On the sending device, open `http://MAC-IP:8001` in a browser, choose a file,
and send it. Duplicate names receive a numeric suffix. Use it only between
trusted devices on a private Wi-Fi network: the server has no password and uses
unencrypted HTTP. Stop it with `Ctrl+C` after transferring the file.

## Optional features

Java is an implemented optional feature:

```bash
./install.sh --with-java
./install.sh --with-java --java-version 21
./install.sh --java-version 25
```

Cloud tools can be installed together:

```bash
./install.sh --with-cloud-tools
```

This installs `kubectl` and Azure CLI. macOS uses Homebrew. Ubuntu and WSL use
the latest stable `kubectl` binary and Microsoft's Azure CLI installer.
`--with-containers` remains unsupported and fails explicitly.

The latest upstream fzf release can be selected explicitly:

```bash
./install.sh --with-latest-fzf
```

On Ubuntu/WSL this detects `amd64` or `arm64`, verifies the official release
checksum, and installs fzf under `/usr/local/bin`. On macOS it uses Homebrew's
latest fzf formula. This selection is persisted for later updates.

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
  TPM, optional cloud tools, and Zsh syntax.
- `update` repeats the idempotent installation flow.
- `rollback` restores the newest recorded backup.
- `./uninstall.sh` removes repository-managed links and shell source blocks but
  does not remove system packages or user plugin directories.
- `./uninstall.sh --purge` additionally removes ownership-marked Oh My Zsh/TPM
  directories and installer state/backups after confirmation. System packages
  remain installed.

## Shell aliases

Aliases are defined in `shell/aliases.zsh`. They are created only when the
name is not already defined by the user.

| Alias | Expands to | Purpose |
| --- | --- | --- |
| `shellconfig` | `vi ~/.zshrc` | Edit the Zsh configuration |
| `vimconfig` | `vi ~/.vimrc` | Edit the Vim configuration |
| `tmuxconfig` | `vi ~/.tmux.conf` | Edit the Tmux configuration |
| `reload` | `source ~/.zshrc` | Reload the current Zsh configuration |
| `gs` | `git status` | Show Git status |
| `g` | `git` | Run Git |
| `gc MESSAGE` | `git commit -m MESSAGE` | Create a Git commit |
| `gcd` | `git checkout develop` | Switch to `develop` |
| `gcm` | `git checkout master` | Switch to `master` |
| `c` | `clear` | Clear the terminal |
| `ls` | `ls -a` | List files including hidden files |
| `exp PATH` | Native file opener | Open a file or directory |
| `pbcopy` | Platform clipboard input | Copy stdin to the clipboard |
| `pbpaste` | Platform clipboard output | Paste clipboard contents |

`exp` uses `explorer.exe` on WSL, `open` on macOS, and `xdg-open` on Linux.
`pbcopy` and `pbpaste` use native macOS commands or available WSL, Wayland,
or X11 clipboard tools.

### Tool-specific aliases

These aliases are defined only when the corresponding tool is available:

| Alias | Expands to | Requires |
| --- | --- | --- |
| `co` | `copilot` | GitHub Copilot CLI |
| `d` | `docker` | Docker |
| `dc` | `docker compose` | Docker Compose |
| `dml` | `docker image ls` | Docker |
| `dcl` | `docker container ls` | Docker |
| `dclg` | `docker compose logs` | Docker Compose |
| `dcps` | `docker compose ps` | Docker Compose |
| `ds` | `docker ps` | Docker |
| `dp` | `docker pull` | Docker |
| `pml` | `podman image ls` | Podman |
| `pcl` | `podman container ls` | Podman |
| `pmi` | `podman image inspect` | Podman |
| `pci` | `podman container inspect` | Podman |
| `pnl` | `podman network ls` | Podman |
| `pni` | `podman network inspect` | Podman |
| `k` | `kubectl` | Kubernetes CLI |
| `klist` | `kubectl config get-contexts` | Kubernetes CLI |
| `azl` | `az login` | Azure CLI |

For example:

```zsh
gs
gc "Update documentation"
exp .
printf '%s\n' "hello" | pbcopy
```

## Shell functions

Functions are defined in `shell/functions.zsh`. All public functions support
`-h` or `--help`.

| Function | Usage | Purpose |
| --- | --- | --- |
| `servefilesAt` | `servefilesAt [DIRECTORY]` | Serve a directory over HTTP on port 8000 |
| `download` | `download` | Change to `~/Downloads` or `~/downloads` |
| `copyip` | `copyip` | Detect the local IP and copy it to the clipboard |
| `idea` | `idea [PATH ...]` | Open IntelliJ IDEA |
| `configure_adb` | `configure_adb` | Find Android SDK tools and configure `adb` |
| `mci` | `mci` | Run Maven `clean install` |
| `mcc` | `mcc` | Run Maven `clean compile` |
| `mc` | `mc` | Run Maven `clean` |
| `mcp` | `mcp` | Run Maven `clean package` |
| `mdt` | `mdt` | Display the Maven dependency tree |

Examples:

```zsh
servefilesAt "$HOME/Downloads"
download
copyip
idea .
mci
mdt
```

Maven functions use `./mvnw` when the current project provides it and otherwise
use `mvn` from `PATH`. `copyip` supports macOS, Linux, and WSL; it prints the
address when no clipboard utility is available. `idea` supports the macOS
application, a Linux `idea` command, WSL `idea.exe`, and `/opt/idea`.

### Android and Docker functions

`configure_adb` checks `PATH`, WSL's `adb.exe`, common Android SDK locations,
`ANDROID_HOME`, and `ANDROID_SDK_ROOT`. It does not create an alias when no
Android SDK tool is found.

When Docker is available, these functions are also defined:

| Function | Usage | Purpose |
| --- | --- | --- |
| `dmi` | `dmi IMAGE_NAME` | Open a temporary interactive shell and remove the container on exit |
| `dmb` | `dmb IMAGE_NAME [DOCKERFILE]` | Build an image from the current directory |
| `dmd` | `dmd IMAGE_NAME` | Force-remove a Docker image |

Examples:

```zsh
dmi ubuntu:24.04
dmb my-app
dmb my-app Dockerfile.dev
dmd old-image
```

The internal `_define_alias_if_missing` and `_maven` helpers are implementation
details and are not intended to be called directly.

Aliases and conditional functions are evaluated whenever Zsh starts or
`~/.zshrc` is sourced. After installing a supported tool manually, run:

```zsh
source ~/.zshrc
```

## Oh My Zsh web-search plugin

The configuration enables Oh My Zsh's built-in `web-search` plugin. It is
installed as part of Oh My Zsh rather than as a separate apt or Homebrew
package. It provides web-search helper commands such as `google`, `github`,
and other provider commands supported by the installed Oh My Zsh version.

List the available commands in the current session with:

```zsh
alias | grep -E '^(google|github|bing|duckduckgo|stackoverflow)='
```

The exact provider aliases can vary with the Oh My Zsh version and are only
available when their required browser/open command is supported.

The plugin opens the search URL with the platform's browser launcher. It
requires a graphical browser environment: macOS uses `open`, Linux uses
`xdg-open`, and WSL commonly uses `wslview` or `explorer.exe`. The disposable
Ubuntu Docker test image is headless, so web-search commands cannot open a
browser there.

## fzf completion

The installer loads fzf's official Zsh integration when available. Use
`**<TAB>` for context-sensitive fuzzy completion:

```zsh
cd **<TAB>
vim **<TAB>
kill -9 **<TAB>
```

`Ctrl-R` opens fuzzy history search. `ps **<TAB>` intentionally performs file
completion because `ps` does not request process completion; use `ps -ef | fzf`
to interactively filter the process list. Completion uses a full-height fzf
window by default; customize it with `FZF_COMPLETION_OPTS`, for example:

```zsh
export FZF_COMPLETION_OPTS="--height=40%"
```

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
