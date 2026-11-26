# mise

`config.toml` contains shared runtime pins and tools for macOS and Omarchy.
Both platforms link it to `~/.config/mise/config.toml`.

## Platform defaults

Omarchy supplies bundled CLI defaults through `/etc/mise/conf.d/`. Leave those
tools out of the shared config to preserve Omarchy's settings, including agent
CLI automatic updates. Entries in the shared config override system defaults.

On macOS, `symlink-macos.sh` also links `macos/mise/tools.toml` to
`~/.config/mise/conf.d/tools.toml` for Codex, GitHub CLI, OpenCode, and ghui.
That supplement is installed only on macOS.

After pulling changes on macOS, run from the repository root:

```sh
make symlink-macos
make mise
```

Add macOS CLI defaults to `macos/mise/tools.toml`. Add cross-platform tools and
runtime pins to `mise/config.toml`.

## Updates

Run `mise upgrade` on macOS to update tools that track `latest`.
Omarchy manages automatic updates for its agent CLIs.

To inspect which config supplies each tool:

```sh
mise config ls
mise ls
```
