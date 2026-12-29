#!/bin/sh
# Checks every recipe and view as a new user's Barn would load them, and fails on a warning too: a name Barn
# doesn't set is a bug in a shared recipe.
#
#   [BARN=/path/to/barn] scripts/check.sh
set -u
warnings=$(mktemp "${TMPDIR:-/tmp}/barn-cookbook.XXXXXX") || exit 1
trap 'rm -f "$warnings"' EXIT
"${BARN:-barn}" cookbook check "$(cd "$(dirname "$0")/.." && pwd -P)" barn-cookbook 2>"$warnings"
status=$?
cat "$warnings" >&2
[ "$status" -eq 0 ] && [ ! -s "$warnings" ]
