#!/usr/bin/env bash
# Collect the desktop configuration (sway, kanshi, noctalia, rio, flatpak
# overrides, default applications) of this machine into config/desktop/<id>/ so that machines can be compared with diff.
#
# Sway on Fedora Atomic is configured in three layers; a file in a later
# layer replaces a file with the same name in an earlier one:
#   1. image   /usr/share/sway/config.d/*.conf
#   2. system  /etc/sway/config.d/*.conf
#   3. user    ~/.config/sway/config.d/*.conf
# All three layers are copied, plus the list of files that actually win.
#
# Privacy: the home path and the user name are replaced by /home/<user> and
# <user>; secrets in noctalia's settings.json and in flatpak overrides are
# replaced by <redacted>. `flatpak permissions` is left out on purpose, it
# lists private file paths.
# Monitor serial numbers in kanshi and sway output names become <serial>.
# The script prints remaining hits for user and host name at the end.
# Always review the result before committing.
#
# Usage:
#   scripts/collect-desktop-config.sh            # write config/desktop/<id>/
#   scripts/collect-desktop-config.sh <outdir>   # write somewhere else
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
id="$("$repo/scripts/machine-id.sh")"
out="${1:-$repo/config/desktop/$id}"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
user="$(id -un)"
host="$(hostnamectl hostname 2>/dev/null || hostname)"

# Build in a temp dir and swap it in at the end, so reruns are idempotent.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# copy_glob <dest-subdir> <files...>: copy existing regular files only.
copy_glob() {
  local dest="$tmp/$1"
  shift
  local f
  for f in "$@"; do
    [[ -f "$f" ]] || continue
    mkdir -p "$dest"
    cp -- "$f" "$dest/"
  done
}

# Layer 1: image
copy_glob usr/share/sway/config.d /usr/share/sway/config.d/*.conf
# Layer 2: system (/etc)
copy_glob etc/sway /etc/sway/config /etc/sway/environment
copy_glob etc/sway/config.d /etc/sway/config.d/*.conf
# Layer 3: user
copy_glob home/.config/sway "$cfg/sway/config" "$cfg/sway/environment"
copy_glob home/.config/sway/config.d "$cfg"/sway/config.d/*
# Helper scripts called from the sway config (e.g. exec nu ~/.config/sway/scripts/…)
copy_glob home/.config/sway/scripts "$cfg"/sway/scripts/*
copy_glob home/.config/kanshi "$cfg/kanshi/config"
# Noctalia 5 uses TOML (config plus GUI overrides in the state dir); a leftover
# v4 settings.json is ignored there.
if rpm -q noctalia >/dev/null 2>&1; then
  copy_glob home/.config/noctalia "$cfg"/noctalia/*.toml
  copy_glob home/.local/state/noctalia \
    "${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/settings.toml"
else
  copy_glob home/.config/noctalia "$cfg"/noctalia/*.json
fi
# Rio terminal: config, launcher, Thunar ("open terminal here") helper
data="${XDG_DATA_HOME:-$HOME/.local/share}"
copy_glob home/.config/rio "$cfg/rio/config.toml"
copy_glob home/.config/xfce4 "$cfg/xfce4/helpers.rc"
copy_glob home/.local/share/applications "$data/applications/com.rioterm.Rio.desktop"
copy_glob home/.local/share/xfce4/helpers "$data/xfce4/helpers/rio.desktop"
# Default applications
copy_glob home/.config "$cfg/mimeapps.list"
# Flatpak overrides: system-wide and per user
copy_glob var/lib/flatpak/overrides /var/lib/flatpak/overrides/*
copy_glob home/.local/share/flatpak/overrides \
  "$data"/flatpak/overrides/*

# Extra files in the user's sway dir (e.g. backups) are listed, not copied.
if [[ -d "$cfg/sway" ]]; then
  find "$cfg/sway" -mindepth 1 -maxdepth 1 ! -name config ! -name config.d \
    ! -name environment ! -name scripts -printf '%f\n' | sort >"$tmp/sway-user-extra-entries.txt"
  [[ -s "$tmp/sway-user-extra-entries.txt" ]] || rm -f "$tmp/sway-user-extra-entries.txt"
fi

# Effective sway drop-ins after layering (same helper sway itself uses).
layered=/usr/libexec/sway/layered-include
if [[ -x "$layered" ]]; then
  gen="$("$layered" "/usr/share/sway/config.d/*.conf" "/etc/sway/config.d/*.conf" \
    "$cfg/sway/config.d/*.conf")"
  sed -E "s/^include '(.*)'$/\1/" "$gen" >"$tmp/sway-effective-includes.txt"
fi

# rpm_version <package...>: print the first installed package, or "not installed".
rpm_version() {
  local p
  for p in "$@"; do
    if rpm -q "$p" >/dev/null 2>&1; then
      rpm -q "$p"
      return
    fi
  done
  echo 'not installed'
}

# Versions
{
  printf 'sway: %s\n' "$(sway --version 2>/dev/null || echo 'not installed')"
  printf 'kanshi: %s\n' "$(rpm_version kanshi)"
  # The noctalia package name differs between images (v5: noctalia; v4: noctalia-shell, noctalia-legacy).
  printf 'noctalia: %s\n' "$(rpm_version noctalia noctalia-shell noctalia-legacy)"
} >"$tmp/versions.txt"

# Noctalia: redact secrets, then list deviations from the shipped defaults.
noct_default=/etc/xdg/quickshell/noctalia-shell/Assets/settings-default.json
if [[ -f "$tmp/home/.config/noctalia/settings.json" ]] && command -v python3 >/dev/null; then
  python3 -I - "$tmp/home/.config/noctalia/settings.json" "$noct_default" \
    "$tmp/noctalia-settings-vs-default.txt" <<'EOF'
import json, os, re, sys

path, default_path, diff_path = sys.argv[1:4]
secret = re.compile(r"(api_?key|token|password|secret)", re.I)

def redact(node):
    if isinstance(node, dict):
        for k, v in node.items():
            if isinstance(v, str) and v and secret.search(k):
                node[k] = "<redacted>"
            else:
                redact(v)
    elif isinstance(node, list):
        for v in node:
            redact(v)

with open(path) as f:
    data = json.load(f)
redact(data)
loc = data.get("location", {})
if loc.get("name"):
    loc["name"] = "<location>"
with open(path, "w") as f:
    json.dump(data, f, indent=4, sort_keys=True)
    f.write("\n")

if os.path.isfile(default_path):
    with open(default_path) as f:
        default = json.load(f)
    lines = []

    def diff(a, b, p=""):
        if isinstance(a, dict) and isinstance(b, dict):
            for k in sorted(set(a) | set(b)):
                if k not in b:
                    lines.append(f"+ {p}{k} = {json.dumps(a[k], sort_keys=True)}")
                elif k not in a:
                    lines.append(f"- {p}{k}")
                else:
                    diff(a[k], b[k], f"{p}{k}.")
        elif a != b:
            lines.append(f"~ {p[:-1]}: {json.dumps(b, sort_keys=True)} -> "
                         f"{json.dumps(a, sort_keys=True)}")

    diff(data, default)
    with open(diff_path, "w") as f:
        f.write("# noctalia settings.json vs. shipped settings-default.json\n")
        f.write("# ~ changed (default -> current), + only in current, - only in default\n")
        f.write("\n".join(lines) + "\n")
EOF
fi

# Noctalia 5: redact secrets in TOML files (string values only, not switches).
for dir in "$tmp/home/.config/noctalia" "$tmp/home/.local/state/noctalia"; do
  [[ -d "$dir" ]] || continue
  find "$dir" -name '*.toml' -exec sed -i -E \
    's/^([^=]*(api_?key|token|password|secret)[^=]*)= *".+/\1= "<redacted>"/I' {} +
done

# Flatpak overrides: redact environment variables that look like secrets.
for dir in "$tmp/var/lib/flatpak/overrides" "$tmp/home/.local/share/flatpak/overrides"; do
  [[ -d "$dir" ]] || continue
  find "$dir" -type f -exec sed -i -E \
    's/^([^=]*(api_?key|token|password|secret)[^=]*)=.*/\1=<redacted>/I' {} +
done

# Monitor names in kanshi and sway ("<make> <model> <serial>"): the last
# word is the monitor's serial number, replace it.
for dir in "$tmp/home/.config/kanshi" "$tmp/home/.config/sway"; do
  [[ -d "$dir" ]] || continue
  find "$dir" -type f -exec sed -i -E \
    's/(output[[:space:]]+"[^"]* )[^" *]+"/\1<serial>"/g' {} +
done

# Redact home path and user name in all collected text files.
home_real="$(readlink -f "$HOME")"
find "$tmp" -type f -print0 | xargs -0 -r sed -i \
  -e "s#${home_real}#/home/<user>#g" \
  -e "s#${HOME}#/home/<user>#g" \
  -e "s#\\b${user}\\b#<user>#g"

rm -rf "$out"
mkdir -p "$(dirname "$out")"
cp -R "$tmp" "$out"
chmod -R u+rwX,go+rX "$out"

echo "written: ${out#"$repo"/}"
# Host names are not replaced automatically (too generic); show hits instead.
if grep -rnwF -- "$host" "$out" >/dev/null 2>&1; then
  echo "warning: host name found, redact by hand:" >&2
  grep -rnwF -- "$host" "$out" >&2
fi
