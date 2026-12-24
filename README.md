# DEVELOPMENT TOOLS

Portable command-line development environment configuration for macOS, Ubuntu,
and Ubuntu under WSL.

This repository manages Zsh, Vim, Tmux, fzf, ripgrep, custom commands, and
optional Java setup.

## Prerequisites

Before running the installer, the machine must have:

- macOS, Ubuntu, or Ubuntu under WSL
- A working terminal
- Bash, which is included on supported systems
- Internet access
- Permission to install packages
  - Homebrew may request an administrator password on macOS.
  - `sudo` access is required for Ubuntu/WSL package installation.

Git is one of the tools installed by this project, but Git is also needed to
clone this repository. If Git is not available yet, either install Git using
the operating system's bootstrap method or download the repository as a ZIP
file and extract it.

### If Git or curl is missing

#### Ubuntu or WSL

Install the small bootstrap set first:

```bash
sudo apt-get update
sudo apt-get install -y git curl ca-certificates
```

Then clone and install:

```bash
git clone https://github.com/pramod-khalkar/development-environment.git
cd development-environment
./install.sh
```

#### macOS

macOS normally includes `curl`. If Git is unavailable, install Apple's
Command Line Tools:

```bash
xcode-select --install
```

After the installation completes:

```bash
git clone https://github.com/pramod-khalkar/development-environment.git
cd development-environment
./install.sh
```

#### Neither Git nor curl is available

Download the repository ZIP from GitHub using a browser, extract it, open a
terminal in the extracted directory, and run:

```bash
./install.sh
```

The installer then installs Git and the remaining supported development tools
through the platform package manager.

The installer obtains the remaining required tools through:

| Platform | Package manager |
| --- | --- |
| macOS | Homebrew |
| Ubuntu/WSL | apt |

The installer itself installs Git, Zsh, Vim, Tmux, fzf, ripgrep, Python 3, jq, Oh My Zsh,
Zsh plugins, TPM, and the repository custom commands. Java is installed only
when `--with-java` is specified.

## Quick start

From the repository directory:

```bash
./install.sh
```

For a new machine:

```bash
git clone https://github.com/pramod-khalkar/development-environment.git
cd development-environment
./install.sh
source ~/.zshrc
./install.sh doctor
```

Review the planned changes first when needed:

```bash
./install.sh --dry-run --yes
```

The installer checks the platform and existing prerequisites, installs only
missing required tools, backs up files before changing them, links the active
configuration, and runs verification.

During an interactive installation, it asks whether Zsh should become the
default login shell. Use `--set-default-shell` to explicitly enable this in
automation. The `--yes` option alone does not change the default shell.
After a successful interactive shell change, the installer starts `zsh -l`
immediately so the current terminal loads the updated configuration.

### What to expect from `./install.sh`

When run on an existing Zsh installation, the installer does not replace the
whole shell configuration. It adds one managed block to each file if that
block is not already present:

```zsh
# BEGIN pramod-khalkar-dev-tools
if [[ -r "<CONFIGURATION-LINK>/shell/zshrc" ]]; then
  source "<CONFIGURATION-LINK>/shell/zshrc"
fi
# END pramod-khalkar-dev-tools
```

The same block is added to `~/.zprofile`, with `shell/zprofile` as the source
file. `<CONFIGURATION-LINK>` is replaced with the installed machine's
configuration path, such as `/Users/<your-user>/.config/pramod-khalkar-dev-tools`
or `/home/<your-user>/.config/pramod-khalkar-dev-tools`. Existing
`.zshrc` and `.zprofile` content remains in place, and a backup is created
before an existing file is changed.

The installation flow is:

```text
./install.sh
  |
  |-- detect macOS or Ubuntu/WSL
  |-- show the installation plan and ask for confirmation
  |-- install missing packages with Homebrew or apt
  |-- reuse or install Oh My Zsh, Zsh plugins, and TPM
  |-- create the configuration link
  |-- add the managed blocks to .zshrc and .zprofile
  |-- link Vim, IdeaVim, Tmux, and custom commands
  |-- install declared Tmux plugins
  |-- record state and run doctor verification
  `-- print customization locations
```

When a new Zsh session starts, `.zprofile` loads the repository environment
configuration and `.zshrc` loads plugins, aliases, functions, and optional
features:

```text
Zsh startup
  |-- .zprofile -> shell/zprofile
  `-- .zshrc
        |-- shell/plugins.zsh
        |-- shell/aliases.zsh
        |-- shell/functions.zsh
        `-- shell/optional/java.zsh
```

Run this after installation to activate the configuration in the current
terminal:

```bash
source ~/.zshrc
```

Install Java as an optional feature:

```bash
./install.sh --with-java --java-version 21
```

Preview changes without modifying the machine:

```bash
./install.sh --dry-run
```

## Installer commands

```bash
./install.sh --help
./install.sh status
./install.sh doctor
./install.sh update
./install.sh rollback
./uninstall.sh
./uninstall.sh --purge
```

| Command | Purpose |
| --- | --- |
| `--help` | Display all options |
| `--dry-run` | Show planned changes without modifying the machine |
| `status` | Show installed version, state, and managed paths |
| `doctor` | Verify required tools and configuration |
| `update` | Re-run the safe, idempotent installation flow |
| `rollback` | Restore the most recent configuration backup |
| `./uninstall.sh` | Remove managed links, bin command links, and shell blocks |
| `./uninstall.sh --purge` | Also remove ownership-marked setup directories and state after confirmation |

See [`docs/COMMANDS.md`](docs/COMMANDS.md) for the complete command, alias,
function, and managed-file reference.

## Isolated Ubuntu testing

Docker can open a disposable Ubuntu shell with this repository mounted at
`/workspace`:

```bash
./scripts/dev-environment-test-shell.sh
```

Inside the container, run:

```bash
./install.sh --dry-run --yes
./install.sh --yes
./install.sh doctor
./install.sh status
./uninstall.sh
```

The container is removed when the shell exits. Host configuration files and
host-installed packages are not used by the container test.

## Installed components

### Required

- Git
- Zsh
- Oh My Zsh
- `zsh-autosuggestions`
- `zsh-syntax-highlighting`
- `zsh-autopair`
- Vim
- Tmux
- Tmux Plugin Manager
- fzf
- ripgrep
- Python 3
- jq
- Repository custom commands

### Optional

- Java SDK through `--with-java`
- Kubernetes CLI and Azure CLI through `--with-cloud-tools`

Future feature flags may support additional tools, but unsupported flags fail
explicitly rather than silently skipping work.

## Configuration behavior

The installer manages:

```text
~/.zshrc
~/.zprofile
~/.vimrc
~/.ideavimrc
~/.tmux.conf
~/.local/bin/*
```

Existing shell files are preserved. The installer adds one marked source block
instead of replacing the complete file. Existing files are backed up before
links or managed blocks are changed.

Running the installer again is idempotent: it does not duplicate managed
blocks, recreates already-correct links unnecessarily, and reuses tools that
are already installed. Existing user aliases are not overwritten by managed
aliases.

Optional aliases are evaluated whenever Zsh starts or when this is run:

```bash
source ~/.zshrc
```

Therefore, manually installing a supported command later activates its
conditional aliases without rerunning the installer.

## Where to add customizations

| Customization | File or directory |
| --- | --- |
| Common aliases | `shell/aliases.zsh` |
| Shell functions | `shell/functions.zsh` |
| Zsh plugins and Oh My Zsh loading | `shell/plugins.zsh` |
| Environment variables and PATH | `shell/zprofile` |
| Optional feature shell logic | `shell/optional/` |
| Main Zsh loader | `shell/zshrc` |
| Vim settings and vim-plug plugins | `vim/.vimrc` |
| Filetype-specific Vim settings | `vim/vim/ftplugin/` |
| Tmux settings and TPM plugins | `tmux/.tmux.conf` |
| Executable commands | `bin/` |

After changing shell aliases, functions, or environment configuration, apply
the changes to the current Zsh session with:

```bash
source ~/.zshrc
```

New executable files placed in `bin/` are linked into `~/.local/bin/` the next
time the installer runs. Keep scripts portable across macOS, Ubuntu, and WSL,
make them executable, and give each command a concise user-facing name.

The installer links only regular executable files from `bin/`; README files and
non-executable files are ignored. The target command name is the source
filename, so `bin/jsoncheck` becomes `~/.local/bin/jsoncheck`.

On macOS, the profile also adds Docker Desktop's CLI directory when Docker
Desktop is present. Optional aliases remain inactive until their commands are
available in `PATH`.

If no editor is already configured, the profile defaults both `EDITOR` and
`VISUAL` to Vim.

Uninstall is safe by default. It does not remove system packages, existing
Oh My Zsh/TPM directories, or installer backups. The explicit `--purge`
option removes only Oh My Zsh and TPM directories created by this installer,
when ownership was recorded, and removes installer state/backups. System
packages remain installed.

## Where files are stored

There are three different locations to understand:

### 1. Repository checkout

This is the directory created when you clone the repository. The installer
uses this directory as the source of the configuration files.

Example:

```text
/Users/<your-user>/development-environment
```

### 2. Active configuration link

The installer creates this link:

```text
~/.config/pramod-khalkar-dev-tools
```

It points to the repository checkout. Zsh loads the configuration through this
link, so updates to the repository become available after restarting Zsh or
running `source ~/.zshrc`.

### 3. Installer state and backups

The installer stores its version record, platform record, installation history,
and backups here:

```text
~/.local/state/pramod-khalkar-dev-tools/
```

System packages are installed by Homebrew on macOS or apt on Ubuntu/WSL.
They are not copied into the repository or the configuration directory.

## Files managed in your home directory

The installer manages these files and directories:

```text
~/.zshrc                 Loads the repository shell configuration
~/.zprofile              Loads the repository environment setup
~/.vimrc                 Link to the repository Vim configuration
~/.ideavimrc             Link to the repository IdeaVim configuration
~/.tmux.conf             Link to the repository Tmux configuration
~/.local/bin/            Links to executable custom commands
~/.oh-my-zsh/            Oh My Zsh and its configured plugins
~/.tmux/plugins/tpm/     Tmux Plugin Manager
```

Existing `.zshrc` and `.zprofile` content is retained. The installer adds one
marked `pramod-khalkar-dev-tools` source block and creates a backup before
changing an existing managed file.

## Repository map

```text
install.sh              Main installer and maintenance commands
uninstall.sh            Convenience wrapper for uninstall
VERSION                 Current setup release
CHANGELOG.md            Release history
packages/               Core and optional package definitions
shell/                  Zsh configuration, aliases, and functions
vim/                    Vim and IdeaVim configuration
tmux/                   Tmux configuration
bin/                    Executable commands linked into ~/.local/bin
lib/                    Installer support modules
tests/                  Installer tests
scripts/                Disposable testing helpers
docs/                   Detailed documentation
```

## Documentation

- [`docs/INSTALLATION.md`](docs/INSTALLATION.md) - installation and options
- [`docs/COMMANDS.md`](docs/COMMANDS.md) - commands, aliases, and functions
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) - design and responsibilities
- [`docs/TMUX.md`](docs/TMUX.md) - Tmux keys, plugins, and sessions
- [`docs/MAINTENANCE.md`](docs/MAINTENANCE.md) - updates, rollback, uninstall, and releases
- [`docs/PLATFORM-SUPPORT.md`](docs/PLATFORM-SUPPORT.md) - supported platforms
- [`docs/TESTING.md`](docs/TESTING.md) - testing and idempotency checks
- [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) - recovery guidance

Vim continues to use the vim-plug bootstrap inside
[`vim/.vimrc`](vim/.vimrc). Tmux continues to use TPM as declared in
[`tmux/.tmux.conf`](tmux/.tmux.conf).

## Developer and maintainer guide

Use the active top-level directories for all new work.

### Adding a new required tool

1. Add the macOS package to `packages/Brewfile`.
2. Add the Ubuntu package name to `packages/ubuntu-packages.txt`.
3. Add verification to `install.sh doctor`.
4. Update the required-tools list in this README.
5. Update `docs/INSTALLATION.md` and `docs/PLATFORM-SUPPORT.md`.
6. Add or update installer tests.

### Adding an optional tool or feature

1. Add a dedicated flag in `install.sh`, such as `--with-example`.
2. Keep its package installation in the platform-specific installer branch.
3. Put feature-specific shell logic in `shell/optional/`.
4. Make aliases and functions conditional on command or path availability.
5. Record selected feature state under
   `~/.local/state/pramod-khalkar-dev-tools/`.
6. Document the flag, platform behavior, and verification output.

Unsupported future flags must fail explicitly until implemented.

### Adding shell customizations

- Shared aliases belong in `shell/aliases.zsh`.
- Shared functions belong in `shell/functions.zsh`.
- Plugin loading belongs in `shell/plugins.zsh`.
- PATH and environment setup belongs in `shell/zprofile`.
- Do not add machine-specific absolute paths without a platform or
  availability check.

### Updating the installer

Preserve these behaviors:

- Existing user files are backed up before changes.
- Re-running the installer is idempotent.
- Existing managed shell blocks are not duplicated.
- Missing optional tools do not fail core installation.
- `doctor` reports required failures separately from optional warnings.
- `rollback` does not remove system packages automatically.

### Releasing a change

For setup behavior changes:

1. Bump `VERSION`.
2. Update `CHANGELOG.md`.
3. Update affected documentation.
4. Add focused Bats coverage where behavior changed.
5. Run syntax checks, tests, and a dry run.

Vim plugin lifecycle remains in `vim/.vimrc` through vim-plug. Tmux plugin
declarations remain in `tmux/.tmux.conf` through TPM; do not move either
lifecycle into unrelated installer code.
