#!/usr/bin/env bash
# Looks for a new release of https://github.com/dalisoft/kap-gpui and puts the manifest with its version
# and checksum on a branch. CircleCI runs it every hour. The branch starts a job on Windows, which
# installs the app, and then merge.sh.
set -euo pipefail

cd "$(dirname "$0")/.."
# shellcheck source=scripts/github.sh
. scripts/github.sh
manifest=bucket/kap-gpui.json
app_repo=dalisoft/kap-gpui

current=$(jq -r .version "$manifest")
# Pre-releases count. Tags that aren't a plain version don't.
latest=$(api "repos/$app_repo/releases?per_page=100" |
  jq -r '.[] | select(.draft | not) | .tag_name | select(test("^v[0-9]+([.][0-9]+)+$")) | ltrimstr("v")' |
  sort -V | tail -n 1)
[ -n "$latest" ] || { echo "$app_repo has no release" >&2; exit 1; }
if [ "$(printf '%s\n' "$current" "$latest" | sort -V | tail -n 1)" = "$current" ]; then
  echo "Kap GPUI $current is the newest version"
  exit
fi
branch=bump-kap-gpui-$latest
if branch_exists "$branch"; then
  echo "$branch is waiting for its check on Windows"
  exit
fi

url=https://github.com/$app_repo/releases/download/v$latest
file=Kap-$latest-windows-x86_64.zip
hash=$(curl -fsSL "$url/SHA256SUMS" | awk -v file="$file" '$2 == file { print $1 }')
[[ $hash =~ ^[0-9a-f]{64}$ ]] || { echo "v$latest has no checksum for $file" >&2; exit 1; }
new=$(mktemp)
trap 'rm -f "$new"' EXIT
jq --indent 4 --arg version "$latest" --arg url "$url/$file" --arg hash "$hash" \
  '.version = $version | .architecture["64bit"] = {url: $url, hash: $hash}' "$manifest" >"$new"
echo "$current -> $latest"
if [ "${1:-}" = --dry-run ]; then diff "$manifest" "$new" || true; exit; fi

push_commit "$branch" "chore: update kap-gpui to $latest" "$manifest" "$new"
