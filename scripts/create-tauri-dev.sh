#!/usr/bin/env bash
# Create the toolbox "tauri-dev" for Tauri 2 development (used by the
# Tauri course and other teaching projects).
#
# Contents, as found on vivobook-asuslaptop-x515ja-r565ja (2026-12-15):
#   - Fedora toolbox image matching the host's Fedora version
#   - dnf group c-development and the Tauri build dependencies
#   - Rust via rustup, stable toolchain, with CARGO_HOME and RUSTUP_HOME per
#     container in ~/.local/share/toolbox/<container>/ (the nushell config in
#     config/nushell/ sets these paths inside a toolbox)
#   - tauri-cli 2 (cargo tauri)
#
# Safe to run again: every step checks whether it is already done.
#
# Usage:
#   scripts/create-tauri-dev.sh            # container "tauri-dev"
#   scripts/create-tauri-dev.sh <name>     # another container name
set -euo pipefail

box="${1:-tauri-dev}"
deps=(webkit2gtk4.1-devel openssl-devel libappindicator-gtk3-devel
  librsvg2-devel libxdo-devel rustup)
data="$HOME/.local/share/toolbox/$box"

if [[ -e /run/.toolboxenv || -e /run/.containerenv ]]; then
  echo "Run this on the host, not inside a container." >&2
  exit 1
fi

if ! podman container exists "$box"; then
  toolbox create --assumeyes "$box"
fi

# Only call dnf (and sudo) if something is missing.
if ! toolbox run -c "$box" rpm -q --quiet gcc make "${deps[@]}"; then
  toolbox run -c "$box" sudo dnf group install -y c-development
  toolbox run -c "$box" sudo dnf install -y "${deps[@]}"
fi

# Run with bash and explicit paths, independent of the user's login shell.
in_box() {
  toolbox run -c "$box" env \
    CARGO_HOME="$data/cargo" RUSTUP_HOME="$data/rustup" \
    PATH="$data/cargo/bin:/usr/local/bin:/usr/bin:/bin" \
    bash -c "$1"
}

in_box 'command -v cargo >/dev/null || rustup-init -y --no-modify-path --default-toolchain stable'
in_box 'cargo tauri --version >/dev/null 2>&1 || cargo install --locked tauri-cli --version "^2"'
in_box 'rustc --version; cargo tauri --version'
