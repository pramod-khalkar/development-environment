# Platform support

## macOS

Homebrew installs the core command-line tools. The installer supports both
Apple Silicon and Intel Homebrew locations.
If Homebrew is missing, the installer attempts to bootstrap it and reports a
clear error if that cannot be completed.

Optional Java uses the Temurin Homebrew cask. Optional cloud tools use the
`kubernetes-cli` and `azure-cli` Homebrew packages.

## Ubuntu and WSL

The installer uses apt and supports Ubuntu-based environments. Windows
Terminal is not managed by this project; WSL is treated as the supported
Linux environment. Core tools are installed from
`packages/ubuntu-packages.txt`. Optional Java uses the matching OpenJDK apt
package. Optional cloud tools use the latest stable `kubectl` binary and
Microsoft's Azure CLI installer.
Ubuntu/WSL installations require `apt-get`; non-root users also require
`sudo`.
The optional latest-fzf mode uses the official upstream Linux release for
`amd64` and `arm64`.

The disposable Docker test image is Ubuntu 24.04 and creates a passwordless
`tester` account. It is suitable for installer testing but not for validating
password-authenticated `chsh` behavior.

## Not managed

Powerlevel10k, Neovim, Nerd Fonts, iTerm2, Windows Terminal, Docker Desktop,
and general GUI applications are outside the active setup. Docker CLI paths
may be added to the macOS shell environment when Docker Desktop is present.
