# dotfiles

Personal macOS and Omarchy dotfiles.

## Clone

```sh
git clone git@github.com:iamgideonidoko/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

## macOS

![macOS workspace preview](./preview-macos.jpg)

```sh
make macos-setup
```

## Omarchy

![Omarchy workspace preview](./preview-omarchy.jpg)

```sh
make omarchy-setup
```

[Kanata setup and Hyper layers](./kanata/README.md)

## mise

`mise/config.toml` contains shared runtime pins and tools for both platforms.
Omarchy supplies its bundled CLI defaults through `/etc/mise/conf.d/`.
On macOS, `symlink-macos.sh` also links `macos/mise/tools.toml` to
`~/.config/mise/conf.d/tools.toml` for Codex, GitHub CLI, OpenCode, and ghui.

After pulling these changes on macOS, run:

```sh
make symlink-macos
make mise
```

Add macOS CLI defaults to `macos/mise/tools.toml`; add cross-platform tools and
runtime pins to `mise/config.toml`. Run `mise upgrade` on macOS to update tools
that track `latest`. Omarchy manages its agent CLI automatic update settings.
