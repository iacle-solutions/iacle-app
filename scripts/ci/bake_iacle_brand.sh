#!/usr/bin/env bash
# Bake brand/iacle into the tree. IAClé is this repository's product name.
#
# The licence has ONE source: the tracked `iacle.licence` at the repository
# root, the same file a developer bakes with locally. A repo secret was used
# before and drifted: it still held a licence signed by a key the app no longer
# trusted, so CI went red while local bakes passed. `IACLE_BRAND_LICENCE` is
# still honoured as a fallback, but it must not be the only path.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
tracked="$root/iacle.licence"

if [ -f "$tracked" ]; then
  bash "$root/tool/brand.sh" iacle --license "$tracked"
  exit $?
fi

if [ -z "${IACLE_BRAND_LICENCE:-}" ]; then
  echo "::error::No licence: neither $tracked nor IACLE_BRAND_LICENCE is present. Refusing to bake."
  exit 66
fi

umask 077
licence="$(mktemp)"
cleanup() {
  rm -f "$licence"
}
trap cleanup EXIT
printf '%s' "$IACLE_BRAND_LICENCE" > "$licence"
bash "$root/tool/brand.sh" iacle --license "$licence"
