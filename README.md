# 🛠️ Development Tools

`pramod-khalkar-dev-tools` is a portable command-line development environment
for 🍎 macOS, 🐧 Ubuntu, and 🪟 Ubuntu under WSL. It installs and configures
Zsh, Vim, Tmux, terminal utilities, and useful custom commands while
preserving existing user configuration.

## 🚀 Quick start

### 🍎 macOS

```bash
git clone https://github.com/pramod-khalkar/development-environment.git
cd development-environment
./install.sh
```

### 🐧 Ubuntu or 🪟 WSL

Install the small bootstrap set if Git or curl is not already available:

```bash
sudo apt-get update
sudo apt-get install -y git curl ca-certificates
```

Then install:

```bash
git clone https://github.com/pramod-khalkar/development-environment.git
cd development-environment
./install.sh
```

The installer asks before making changes, installs missing dependencies, backs
up files before changing them, and runs verification. During an interactive
installation it can also ask to make Zsh the default login shell. If that
change succeeds, the current terminal is immediately replaced with `zsh -l`.

### 🔄 Basic lifecycle commands

| Action | Command |
| --- | --- |
| Preview changes | `./install.sh --dry-run --yes` |
| Install | `./install.sh` |
| Update safely | `./install.sh update` |
| Check installation | `./install.sh doctor` |
| Show installed version and paths | `./install.sh status` |
| Restore the latest backup | `./install.sh rollback` |
| Uninstall managed setup | `./uninstall.sh` |
| Uninstall and purge installer-owned state | `./uninstall.sh --purge` |

`--yes` skips installer confirmation but does not change the default shell.
Use `--set-default-shell` when that behavior is explicitly wanted:

```bash
./install.sh update --set-default-shell
```

Uninstall does not remove system packages. After uninstalling, restart the
current shell with `exec zsh -l` so removed aliases and functions are cleared.

## ✨ Optional features

Install Java (version selection also enables Java installation):

```bash
./install.sh --with-java --java-version 21
./install.sh --java-version 25
```

`JAVA_HOME` is configured automatically for new Zsh sessions and after
running `source ~/.zshrc`. The current parent shell cannot be changed by a
child installer process; use `exec zsh -l` to reload it immediately.
When changing Java versions, older JDKs remain installed, but `JAVA_HOME`
points to the version selected by the latest install or update.

Install Kubernetes CLI and Azure CLI:

```bash
./install.sh --with-cloud-tools
```

Install the latest upstream fzf release:

```bash
./install.sh --with-latest-fzf
```

On Ubuntu/WSL, the installer detects `amd64` or `arm64`, verifies the official
release checksum, and installs fzf under `/usr/local/bin`. On macOS, it uses
Homebrew's latest fzf formula.

Selections are saved and reused by later `update` runs. Unsupported future
options fail explicitly instead of silently doing nothing.

## ⌨️ Commands

The installer commands are:

| Command or option | What it does |
| --- | --- |
| `--help` | Shows installer usage and options |
| `--dry-run` | Previews actions without changing the machine |
| `--yes` | Skips confirmation prompts |
| `--set-default-shell` | Explicitly selects Zsh as the default login shell |
| `--with-java` | Installs the optional Java SDK |
| `--java-version VERSION` | Selects and installs Java; default is 21 |
| `--with-cloud-tools` | Installs `kubectl` and Azure CLI |
| `--with-latest-fzf` | Installs the latest upstream fzf release |
| `status` | Shows setup version, repository, state, and managed paths |
| `doctor` | Verifies required tools and reports optional tools |
| `update` | Re-runs the idempotent installation flow |
| `rollback` | Restores the latest installer backup |
| `./uninstall.sh` | Removes managed links and shell blocks |
| `./uninstall.sh --purge` | Also removes installer-owned state and backups |

Repository commands linked into `~/.local/bin/` include:

| Command | Purpose |
| --- | --- |
| `jsoncheck` | Validates and summarizes a JSON file |
| `receive-file` | Temporarily receives files from a browser over trusted local Wi-Fi |

Run either command with `--help` for usage.

See [`docs/COMMANDS.md`](docs/COMMANDS.md) for aliases, shell functions, and
the complete custom-command reference.

## 📦 What you get

### ✅ Required tools

- Git
- Zsh and Oh My Zsh
- Oh My Zsh `web-search` plugin
- `zsh-autosuggestions`
- `zsh-syntax-highlighting`
- `zsh-autopair`
- Vim
- Tmux and Tmux Plugin Manager
- fzf
- ripgrep
- Python 3
- jq
- Repository custom commands

### 🧩 Optional tools

- Java SDK with `--with-java`
- Kubernetes CLI and Azure CLI with `--with-cloud-tools`

macOS uses Homebrew. Ubuntu and WSL use apt for core packages; the supported
cloud-tool installers are used for `kubectl` and Azure CLI where required.
Existing tools are reused and only missing components are installed.

## ⚙️ Configuration and shell behavior

The installer preserves existing configuration and adds one marked source block
to `.zshrc` and `.zprofile` instead of replacing their contents. It creates
links for Vim, IdeaVim, Tmux, and executable custom commands.

| Managed path | Purpose |
| --- | --- |
| `~/.zshrc` | Loads aliases, functions, plugins, and optional features |
| `~/.zprofile` | Loads PATH and environment setup |
| `~/.vimrc` | Links to the repository Vim configuration |
| `~/.ideavimrc` | Links to the repository IdeaVim configuration |
| `~/.tmux.conf` | Links to the repository Tmux configuration |
| `~/.local/bin/` | Links executable files from `bin/` |
| `~/.config/pramod-khalkar-dev-tools` | Active link to this checkout |
| `~/.local/state/pramod-khalkar-dev-tools/` | Version, feature state, and backups |

After editing shell configuration, reload the current Zsh session with:

```bash
source ~/.zshrc
```

If Zsh is already running, `update` cannot reload the parent shell
automatically. Use `exec zsh -l` or `source ~/.zshrc`.

## 🎨 Customization

| Customize | Location |
| --- | --- |
| Aliases | `shell/aliases.zsh` |
| Functions | `shell/functions.zsh` |
| Plugins | `shell/plugins.zsh` |
| PATH and environment | `shell/zprofile` |
| Optional feature logic | `shell/optional/` |
| Vim | `vim/.vimrc` |
| Tmux | `tmux/.tmux.conf` |
| Executable commands | `bin/` |

New executable files in `bin/` are linked the next time the installer runs.
Optional aliases remain inactive until their required command is available.

## 🛡️ Safety and recovery

- Existing files are backed up before links or managed blocks are changed.
- Re-running the installer does not duplicate managed shell blocks.
- `doctor` distinguishes required failures from optional warnings.
- `rollback` restores configuration files but does not uninstall packages.
- Normal uninstall preserves system packages and existing user-owned tools.
- `receive-file` uses unauthenticated, unencrypted HTTP and is intended only
  for trusted private Wi-Fi.

## 📚 Documentation

- [`docs/INSTALLATION.md`](docs/INSTALLATION.md) - installation options and platform behavior
- [`docs/COMMANDS.md`](docs/COMMANDS.md) - aliases, functions, and custom commands
- [`docs/MAINTENANCE.md`](docs/MAINTENANCE.md) - update, rollback, uninstall, and versioning
- [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) - common recovery steps
- [`docs/PLATFORM-SUPPORT.md`](docs/PLATFORM-SUPPORT.md) - supported platforms
- [`docs/TMUX.md`](docs/TMUX.md) - Tmux keys, plugins, and sessions
- [`docs/TESTING.md`](docs/TESTING.md) - syntax, integration, and idempotency checks
- [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) - contributor and release guidance
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) - implementation responsibilities
