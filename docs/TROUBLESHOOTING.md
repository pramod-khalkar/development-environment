# Troubleshooting

Use `./install.sh status` to inspect the recorded installation and
`./install.sh doctor` to identify missing required tools.

The initial installation plan is a pre-install snapshot. It may show a core
tool as missing before apt or Homebrew installs it. The final doctor output is
the authoritative result; all core tools should pass there.

If apt reports a package was installed but doctor cannot find it, rerun:

```bash
./install.sh update --yes
./install.sh doctor
```

The Ubuntu installer prevents apt from consuming the remaining package
manifest entries, so a fresh install should verify fzf, ripgrep, Python 3,
and jq successfully.

## GitHub username/password prompt

The installer clones public repositories for Oh My Zsh, Zsh plugins, and TPM.
Those clones should not require a GitHub username or password. The installer
disables interactive Git credentials and fails with an error instead of
waiting for a prompt.

If cloning fails, check:

- Internet connectivity inside the container.
- Corporate proxy or VPN settings.
- Whether GitHub is reachable:

  ```bash
  git ls-remote https://github.com/ohmyzsh/ohmyzsh.git
  ```

- Whether the prompt came from cloning this repository itself rather than
  from the installer. A private repository requires appropriate GitHub access.

## fzf Zsh integration on Ubuntu

Some Ubuntu/Debian fzf packages do not support the newer `fzf --zsh` option.
The managed `shell/plugins.zsh` checks support before invoking it, then falls
back to the available Ubuntu and Homebrew integration files. This avoids
printing `unknown option: --zsh` and uses a built-in history widget if no
integration files are available.

The `**<TAB>` completion is context-sensitive. For example:

```zsh
cd **<TAB>          # fuzzy-select directories
vim **<TAB>         # fuzzy-select files
kill -9 **<TAB>     # fuzzy-select processes
```

`ps **<TAB>` is not a process selector; `ps` receives filename completion.
Use `ps aux`, `ps -ef`, or `ps -ef | fzf` to browse processes.

`bindkey '^I'` checks the Zsh binding for Tab. It should report
`fzf-completion`. `^R` is the control-code notation for Ctrl-R. Completion
uses a full-height fzf window by default and can be resized with
`FZF_COMPLETION_OPTS`.

After manually installing an optional tool, open a new shell or run:

```bash
source ~/.zshrc
```

Conditional aliases are evaluated when Zsh starts, so the installer does not
need to be rerun just to activate an alias for a newly available command.

## Oh My Zsh web-search does not open

Use a search helper with quoted terms:

```zsh
google "zsh web search"
github "fzf completion"
stackoverflow "bash error"
```

These helpers open a browser through the platform's opener. macOS requires
`open`, Linux requires `xdg-open`, and WSL commonly uses `wslview` or
`explorer.exe`. The disposable Ubuntu Docker image has no graphical browser,
so the helpers cannot open a page there. Confirm that the plugin loaded with:

```zsh
whence -f google
```

## Default shell and current sessions

The installer checks the account's configured login shell, not only
`$SHELL` or `echo $0`. If it is already Zsh, no shell-change prompt is shown.
If `chsh` succeeds in an interactive session, the installer starts `zsh -l`.
If authentication fails, the installation continues; use:

```bash
sudo passwd "$USER"       # only where appropriate
chsh -s "$(command -v zsh)"
exec zsh -l
```

Do not run `source ~/.zshrc` from Bash because the file contains Zsh syntax.
If Java was installed while Zsh was already running, sourcing the managed
configuration refreshes Zsh's command cache before calculating `JAVA_HOME`.

On Ubuntu, verify the result with:

```bash
getent passwd "$USER" | cut -d: -f7
```

It should print `/usr/bin/zsh` (or the installed Zsh path).
