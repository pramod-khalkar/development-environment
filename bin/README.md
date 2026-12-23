# Repository commands

Executable files in this directory are linked into `~/.local/bin` by the
installer. Non-executable files, including this README, are ignored.

To add a command:

```bash
cat > bin/my-command
chmod +x bin/my-command
./install.sh --yes
```
