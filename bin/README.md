# Repository commands

Executable files in this directory are linked into `~/.local/bin` by the
installer. Non-executable files, including this README, are ignored.

To add a command:

```bash
cat > bin/my-command
chmod +x bin/my-command
./install.sh --yes
```

Included command:

```bash
receive-file
```

This starts a temporary HTTP upload page for receiving files from a browser
over trusted local Wi-Fi. It saves files under
`~/Downloads/From Android/`. The server has no authentication or encryption,
so stop it after use and never expose it to a public or guest network.
