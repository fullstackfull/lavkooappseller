#!/usr/bin/env bash
#
# Carry the backend's recorded seller v3 answer shapes into this repository (K-V1.3).
#
# The files under test/fixtures/seller_v3_shapes are NOT written here. They are written by
# tests/Feature/SellerV3/AnswerShapesTest in fullstackfull/lavkoo, against a real database, and copied
# across unchanged -- that is the whole point: the app's fixtures are the server's own rendering of its
# answers rather than a payload somebody captured by hand and pasted into a test.
#
# Usage, from the root of this repository:
#
#   tool/sync_seller_v3_shapes.sh /path/to/lavkoo
#
# Then run `flutter test test/seller_v3_answer_shapes_test.dart`. If it is red, the server has moved a
# key the app reads: fix the app, do not edit the fixture. If a key was ADDED, the test names it and you
# either read it or list it as deliberately unread, with the reason, in that test.
#
# There is no step in this repository's CI that does this on its own: a cloud job here cannot read the
# backend repository without a cross-repository credential, which is an owner decision. Until there is
# one, this script is the carry-over, and the backend commit it ran against is written into
# test/fixtures/seller_v3_shapes/SOURCE.txt so a stale copy can at least be recognised.
set -euo pipefail

backend="${1:-}"
if [[ -z "$backend" ]]; then
  echo "usage: tool/sync_seller_v3_shapes.sh /path/to/a/lavkoo/checkout" >&2
  exit 64
fi

source_dir="$backend/docs/gcc/seller-v3-shapes"
if [[ ! -d "$source_dir" ]]; then
  echo "no $source_dir: is $backend a checkout of fullstackfull/lavkoo?" >&2
  exit 66
fi

target_dir="$(cd "$(dirname "$0")/.." && pwd)/test/fixtures/seller_v3_shapes"
mkdir -p "$target_dir"
rm -f "$target_dir"/*.json

cp "$source_dir"/*.json "$target_dir"/

# Two whole answers of a server that serves a market this app was not built for (ASeventhMarketIsToldToBothAppsTest).
seventh_dir="$(dirname "$target_dir")/a_seventh_market"
mkdir -p "$seventh_dir"
cp "$backend"/docs/gcc/a-seventh-market/{storefronts,seller-markets}.json "$seventh_dir"/

{
  echo "The shapes in this folder were copied from fullstackfull/lavkoo by tool/sync_seller_v3_shapes.sh."
  echo "Do not edit them here: edit the answer, re-record them there, and run the script again."
  echo
  echo "backend branch: $(git -C "$backend" rev-parse --abbrev-ref HEAD)"
  echo "backend commit: $(git -C "$backend" rev-parse HEAD)"
  echo "copied files:   $(ls -1 "$target_dir"/*.json | grep -v '/MANIFEST.json$' | wc -l | tr -d ' ')"
} > "$target_dir/SOURCE.txt"

echo "copied $(ls -1 "$target_dir"/*.json | grep -v '/MANIFEST.json$' | wc -l | tr -d ' ') shapes and their manifest into test/fixtures/seller_v3_shapes"
echo "now run: flutter test test/seller_v3_answer_shapes_test.dart test/a_seventh_market_over_the_servers_answer_test.dart"
