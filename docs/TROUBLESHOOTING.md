# Troubleshooting

Use `./install.sh status` to inspect the recorded installation and
`./install.sh doctor` to identify missing required tools.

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

Some Ubuntu/Debian fzf packages make `fzf --zsh` reference
`/usr/share/doc/fzf/examples/key-bindings.zsh` even when that file is not
installed. The managed `shell/plugins.zsh` checks the available package and
Homebrew locations directly. If those files are unavailable, it uses a
built-in fzf history widget. It also configures fzf directly instead of
loading Oh My Zsh's duplicate `fzf` plugin, which avoids the Debian helper
path issue.

After manually installing an optional tool, open a new shell or run:

```bash
source ~/.zshrc
```

Conditional aliases are evaluated when Zsh starts, so the installer does not
need to be rerun just to activate an alias for a newly available command.
