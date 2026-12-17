#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
manifest="$repo_dir/skills/manifest.json"
temp_manifest="$(mktemp)"
existing_manifest="$(mktemp)"
trap 'rm -f "$temp_manifest" "$existing_manifest"' EXIT

if [[ -f "$manifest" ]]; then
  cp "$manifest" "$existing_manifest"
else
  printf '{"skills": []}\n' > "$existing_manifest"
fi

mise exec -- skills list --global --json |
  jq --slurpfile existing "$existing_manifest" '
    ($existing[0].skills // [] | INDEX(.name)) as $previous |
    ([
      .[] | $previous[.name] as $entry |
      {name, source: (.source // $entry.source)} | select(.source != null) |
      if $entry.installSource then . + {installSource: $entry.installSource} else . end
    ] | INDEX(.name)) as $exported |
    {version: 1, agents: ($existing[0].agents // ["codex"]),
      skills: ($previous + $exported | [.[]] | sort_by(.source, .name))}
  ' > "$temp_manifest"

mv "$temp_manifest" "$manifest"
