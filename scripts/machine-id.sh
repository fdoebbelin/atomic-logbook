#!/usr/bin/env bash
# Print the machine ID used throughout this repo.
#
# The ID is derived from the hardware model reported by hostnamectl and
# turned into a lowercase slug, e.g.
#   "Hardware Model: ThinkPad T14 Gen 3"  ->  thinkpad-t14-gen-3
#
# Usage:
#   scripts/machine-id.sh                 # read from hostnamectl
#   scripts/machine-id.sh "Some Model 5"  # slugify a given string (testing)
#
# If two machines share the same model, give the second one the suffix -2
# by hand and note it in its hosts/<id>/README.md.
set -euo pipefail

if [[ $# -gt 0 ]]; then
  model="$*"
else
  model="$(hostnamectl | grep -i "hardware model" | sed 's/^[^:]*:[[:space:]]*//' || true)"
fi

id="$(printf '%s' "$model" \
  | LC_ALL=C tr '[:upper:]' '[:lower:]' \
  | LC_ALL=C sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"

if [[ -z "$id" ]]; then
  echo "error: no hardware model found in 'hostnamectl' output" >&2
  exit 1
fi

printf '%s\n' "$id"
