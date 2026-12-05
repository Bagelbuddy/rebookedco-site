#!/usr/bin/env bash
# Replace crmdemo/ with a fresh dist-crmdemo build, push, and wait for it to go live.
# Usage: scripts/deploy-crmdemo.sh <path-to-dist-crmdemo> [expected-live-string]
set -euo pipefail

SRC="${1:?usage: deploy-crmdemo.sh <dist-crmdemo path> [expected string]}"
EXPECT="${2:-Rebooked CRM}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

test -f "$SRC/index.html" || { echo "no index.html in $SRC" >&2; exit 1; }
test ! -e "$SRC/brand" || { echo "$SRC has a brand/ folder; refusing (client branding leak)" >&2; exit 1; }

cd "$ROOT"
if [ -e crmdemo ]; then git rm -r -q crmdemo; rm -rf crmdemo; fi
cp -r "$SRC" crmdemo
git add crmdemo
git commit -q -m "feat: update /crmdemo build" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
git push -q

for i in $(seq 1 40); do
  if curl -fsS "https://rebookedco.com/crmdemo/?v=$RANDOM" | grep -q "$EXPECT"; then
    echo "LIVE: /crmdemo serves '$EXPECT'"; exit 0
  fi
  sleep 15
done
echo "timed out waiting for live page" >&2; exit 1
