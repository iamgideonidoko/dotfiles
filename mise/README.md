# mise

`config.toml` contains shared runtime pins and tools for macOS and Omarchy.
Both platforms link it to `~/.config/mise/config.toml`.

## Platform defaults

Omarchy 4.6 manages Codex (`openai-codex`), GitHub CLI (`github-cli`), and OpenCode
(`opencode`) as system packages. Keep them out of the shared mise config so mise
shims do not take precedence over those packages. ghui is no longer supplied by
Omarchy; its mise declaration belongs in the shared config for both platforms.

On macOS, `symlink-macos.sh` also links `macos/mise/tools.toml` to
`~/.config/mise/conf.d/tools.toml` for Codex, GitHub CLI, and OpenCode.
That supplement is installed only on macOS.

After pulling changes on macOS, run from the repository root:

```sh
make symlink-macos
make mise
```

Add macOS CLI defaults to `macos/mise/tools.toml`. Add cross-platform tools and
runtime pins to `mise/config.toml`.

On an existing Omarchy installation, verify `openai-codex`, `github-cli`, and
`opencode` are installed before removing any remaining user-level mise declarations
for them. Install agents through Install > AI > CLI and GitHub CLI through
Install > CLI > GitHub. Then run `mise reshim` to refresh the remaining mise shims.

## Updates

Run `mise upgrade` on either platform to update mise-managed tools, including ghui,
within configured version ranges. Exact pins remain unchanged.
Use `mise upgrade <tool> --bump` deliberately to upgrade beyond a configured
version and write the new version to the config.
Run `omarchy update` on Omarchy to update its system packages, including agent CLIs.

To inspect which config supplies each tool:

```sh
mise config ls
mise ls
```
