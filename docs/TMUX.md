# Tmux configuration

The active configuration is `tmux/.tmux.conf` and is linked to:

```text
~/.tmux.conf
```

## Prefix and windows

The prefix is changed from `Ctrl-b` to `Ctrl-a`.

```text
Ctrl-a |    Split horizontally
Ctrl-a -    Split vertically
Ctrl-a r    Reload ~/.tmux.conf
Ctrl-a m    Maximize or restore the current pane
```

## Pane navigation and resizing

```text
Ctrl-a h    Resize left
Ctrl-a j    Resize down
Ctrl-a k    Resize up
Ctrl-a l    Resize right
```

The `vim-tmux-navigator` plugin also supports navigation between Vim and
Tmux panes using `Ctrl-h`, `Ctrl-j`, `Ctrl-k`, and `Ctrl-l`.

## Copy mode

Copy mode uses Vim keys:

```text
v            Begin selection
y            Copy selection and exit copy mode
```

Mouse support is enabled.

On macOS, `y` sends the selection to `pbcopy`. On systems without `pbcopy`,
Tmux uses its regular copy-selection behavior.

## Installed Tmux plugins

TPM manages:

- `christoomey/vim-tmux-navigator`
- `jimeh/tmux-themepack`
- `tmux-plugins/tmux-resurrect`
- `tmux-plugins/tmux-continuum`

TPM is installed at:

```text
~/.tmux/plugins/tpm
```

The configuration sets `TMUX_PLUGIN_MANAGER_PATH` explicitly so TPM can find
the plugin directory during both normal Tmux startup and installer-driven
plugin installation.

The installer installs Tmux before invoking TPM. If Tmux remains unavailable,
TPM installation is stopped with an explicit error rather than allowing TPM's
internal command-not-found error to obscure the cause.

## Useful commands

```bash
tmux new -s <session_name>
tmux ls
tmux attach -t <session_name>
tmux a
tmux detach
tmux kill-session -t <session_name>
```

The shell alias `tmuxconfig` opens `~/.tmux.conf`.
