#!/usr/bin/env bash
set -euo pipefail

[[ $(uname) == Linux ]] && command -v omarchy >/dev/null || { echo 'omarchy-packages.sh requires Omarchy' >&2; exit 1; }

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR="$repo_dir"
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"

packages() {
  sed 's/[[:space:]]*#.*$//; s/^[[:space:]]*//; s/[[:space:]]*$//; /^[[:space:]]*$/d' "$repo_dir/omarchy/$1"
}

install_packages() {
  local source=$1 package
  local -a missing=()
  while IFS= read -r package; do
    if pacman -Q "$package" >/dev/null 2>&1; then
      printf 'Skipping %s (already installed)\n' "$package"
    else
      missing+=("$package")
    fi
  done < <(packages "packages.$source")
  ((${#missing[@]})) || return 0
  if [[ $source == aur ]]; then
    omarchy pkg aur add "${missing[@]}"
  else
    omarchy pkg add "${missing[@]}"
  fi
}

install_executors() {
  local name verify_command install_command
  while IFS=$'\t' read -r name verify_command install_command; do
    [[ -z $name || $name == \#* ]] && continue
    [[ -n $verify_command && -n $install_command ]] || { echo "Invalid executor entry: $name" >&2; return 1; }
    if bash -o pipefail -c "$verify_command" >/dev/null 2>&1; then
      printf 'Skipping %s (already installed)\n' "$name"
      continue
    fi
    printf 'Installing %s\n' "$name"
    bash -o pipefail -c "$install_command"
    bash -o pipefail -c "$verify_command" >/dev/null 2>&1 || { echo "$name installation did not pass verification" >&2; return 1; }
  done < "$repo_dir/omarchy/executors.tsv"
}

update_packages() {
  local source package installed known answer
  local base_dir="${OMARCHY_PATH:-/usr/share/omarchy}/install"
  local -a base_files=("$base_dir"/*.packages)
  [[ -f ${base_files[0]} ]] || { echo "Cannot find Omarchy package lists in $base_dir" >&2; return 1; }
  known=$(cat "${base_files[@]}"; packages packages.pacman; packages packages.aur; packages packages.drop)
  known=$(printf '%s\n' "$known" | sed 's/[[:space:]]*#.*$//; s/^[[:space:]]*//; s/[[:space:]]*$//; /^[[:space:]]*$/d')
  for source in pacman aur; do
    if [[ $source == pacman ]]; then
      installed=$(pacman -Qqen) || return
    else
      installed=$(pacman -Qqem) || return
    fi
    while IFS= read -r package; do
      [[ -n $package ]] || continue
      grep -Fxq -- "$package" <<< "$known" && continue
      printf 'Add %s to omarchy/packages.%s? [y/N] ' "$package" "$source"
      read -r answer <&3 || { printf '\nReview stopped.\n'; return 1; }
      case "$answer" in
        y|Y|yes|YES)
          printf '%s\n' "$package" >> "$repo_dir/omarchy/packages.$source"
          known+=$'\n'"$package"
          ;;
      esac
    done <<< "$installed"
  done
}

case "${1:-}" in
  update)
    update_packages 3<&0
    ;;
  install)
    install_packages pacman
    install_packages aur
    mise install
    install_executors
    ;;
  clean)
    mapfile -t drop_packages < <(packages packages.drop)
    ((${#drop_packages[@]})) && omarchy pkg drop "${drop_packages[@]}"
    for package in "${drop_packages[@]}"; do
      rm -f "$HOME/.local/share/applications/$package.desktop"
    done
    omarchy agent usage update codex --force || true
    rm -f "$HOME/.local/state/omarchy/agents/usage/claude.json" "$HOME/.local/state/omarchy/agents/usage/fireworks.json"
    omarchy update orphan pkgs
    ;;
  audit)
    while IFS= read -r package; do
      pacman -Qi "$package" 2>/dev/null | awk -F': ' '/^(Name|Installed Size|Install Reason|Required By)[[:space:]]*:/ { print }'
      printf '\n'
    done < <(pacman -Qqe | sort)
    ;;
  *)
    echo "Usage: $0 {install|clean|audit|update}" >&2
    exit 64
    ;;
esac
