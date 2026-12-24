#!/usr/bin/env bash
# Checks each manifest against Scoop's schema, and its download against the checksum. It installs nothing.
set -euo pipefail

cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fsSL -o "$work/schema.json" https://raw.githubusercontent.com/ScoopInstaller/Scoop/master/schema.json
for manifest in bucket/*.json; do
  check-jsonschema --schemafile "$work/schema.json" "$manifest"
  # update.sh writes the files like this, so a new version changes only its own lines.
  jq --indent 4 . "$manifest" | cmp - "$manifest"
  jq -r '.architecture[] | "\(.hash) \(.url)"' "$manifest" | while read -r hash url; do
    curl -fsSL -o "$work/download" "$url"
    [ "$(sha256sum "$work/download" | cut -d ' ' -f 1)" = "$hash" ] || { echo "$url has another checksum" >&2; exit 1; }
  done
  echo "$manifest is fine"
done
