# Omarchy packages

Run these commands from the repository root.

## Manifests

- `packages.pacman`: packages from configured repositories.
- `packages.aur`: AUR packages.
- `packages.drop`: packages to remove.
- `executors.tsv`: tools with custom installation and verification commands.

## Update installed packages

```sh
make omarchy-update
```

Updates installed packages listed in `packages.pacman` and `packages.aur` using
`yay -S --needed`. Missing packages are skipped; manifests are never modified.
Package manager confirmation prompts remain enabled.

Repository packages use the current local sync database. This command does not
refresh repository databases or perform a full system upgrade. Use `omarchy update`
for regular system upgrades. The target also runs `mise upgrade`, respecting
configured version ranges and exact pins, then updates installed custom executors with an explicit update
command. It stops if an update fails.

`executors.tsv` uses tab-separated name, verification command, installation
command, and optional update command columns. AoE uses `aoe update -y`, Posting uses
`uv tool upgrade posting`, and GitHub extensions update individually. Entries
without an update command (skills, Codex optimization, and AoE sounds) are skipped.

## Apply manifests

```sh
make omarchy-install
```

Installs missing packages, mise tools, and custom executors.

`make omarchy-clean` removes packages declared in `packages.drop` and performs
the script's cleanup tasks. `make omarchy-audit` lists explicitly installed
packages with their installation details.
