# Omarchy packages

Run these commands from the repository root.

## Manifests

- `packages.pacman`: packages from configured repositories.
- `packages.aur`: AUR packages.
- `packages.drop`: packages to remove.
- `executors.tsv`: tools with custom installation and verification commands.

## Refresh manifests

```sh
make omarchy-update
```

Reviews explicitly installed packages missing from your manifests. It excludes
Omarchy's bundled package lists and `packages.drop`, asks before appending each
package to `packages.pacman` or `packages.aur`, and preserves existing entries
and comments. Review `git diff` afterward.

This command does not upgrade packages. Use `omarchy update` for system upgrades.

## Apply manifests

```sh
make omarchy-install
```

Installs missing packages, mise tools, and custom executors.

`make omarchy-clean` removes packages declared in `packages.drop` and performs
the script's cleanup tasks. `make omarchy-audit` lists explicitly installed
packages with their installation details.
