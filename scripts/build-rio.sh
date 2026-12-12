#!/usr/bin/env bash
# Build the Rio terminal from crates.io inside the toolbox "rio-build" and
# install it to ~/.cargo/bin/rio on the host (toolbox shares the home dir).
#
# Creates the toolbox and installs the build dependencies if needed. Safe to
# run again: cargo does nothing if this version is already installed.
#
# Usage:
#   scripts/build-rio.sh              # build the pinned version
#   scripts/build-rio.sh <version>    # build another version
set -euo pipefail

version="${1:-0.5.28}"
box=rio-build
deps=(cargo gcc-c++ cmake freetype-devel fontconfig-devel libxkbcommon-devel glslang)

if ! podman container exists "$box"; then
  toolbox create --assumeyes "$box"
fi

# Only call dnf (and sudo) if something is missing.
if ! toolbox run -c "$box" rpm -q --quiet "${deps[@]}"; then
  toolbox run -c "$box" sudo dnf install -y "${deps[@]}"
fi

# Wayland only, no X11. The separate target dir keeps build artifacts for
# faster rebuilds; it can be deleted at any time.
toolbox run -c "$box" cargo install rioterm --version "$version" \
  --no-default-features --features=wayland \
  --target-dir "$HOME/.cache/rio-build"

"$HOME/.cargo/bin/rio" --version
