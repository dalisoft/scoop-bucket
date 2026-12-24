#!/usr/bin/env bash
# Moves main to the commit that update.sh made and that has been checked: merge.sh <branch>
set -euo pipefail

cd "$(dirname "$0")/.."
# shellcheck source=scripts/github.sh
. scripts/github.sh

# Fails if main has changed since. Then the next hourly run starts again.
merged=yes
jq -n --arg sha "$base" '{sha: $sha, force: false}' |
  api "repos/$repo/git/refs/heads/main" --request PATCH --data @- >/dev/null || merged=
delete_branch "$1"
[ -n "$merged" ]
echo "main is at $base"
