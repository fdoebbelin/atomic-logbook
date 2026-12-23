#!/usr/bin/env bash
# Compare the managed files with the system and, with --apply, install them.
#
#   hosts/_default/files/      defaults for all machines
#   hosts/<id>/files/          this machine only; replaces a default file with
#                              the same path
#
#   files/etc/...   -> /etc/...   (uses sudo)
#   files/home/...  -> $HOME/...
#
# A machine with a file hosts/<id>/no-defaults does not get the defaults.
#
# Without --apply nothing is changed. Files that get replaced are saved to
# ~/.local/state/atomic-logbook/backup/<timestamp>/ first.
#
# Usage:
#   scripts/apply-host.sh                  # show differences
#   scripts/apply-host.sh --apply          # install changed files
#   scripts/apply-host.sh [--apply] <id>   # override the machine ID
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
apply=0
id=""
for arg in "$@"; do
  case "$arg" in
    --apply) apply=1 ;;
    -h | --help)
      sed -n '2,/^set /{/^set /!s/^# \{0,1\}//p}' "${BASH_SOURCE[0]}"
      exit 0
      ;;
    -*)
      echo "unknown option: $arg" >&2
      exit 2
      ;;
    *) id="$arg" ;;
  esac
done
[[ -n "$id" ]] || id="$("$repo/scripts/machine-id.sh")"

# A typo in the ID must not install the defaults on their own
if [[ "$id" == _* || ! -d "$repo/hosts/$id" ]]; then
  echo "unknown machine: hosts/$id" >&2
  exit 1
fi

sources=("$repo/hosts/$id/files")
if [[ -e "$repo/hosts/$id/no-defaults" ]]; then
  echo "defaults: not used (hosts/$id/no-defaults)"
else
  sources+=("$repo/hosts/_default/files")
fi

# Relative path -> file to install; the machine's own files come first
declare -A files=()
for src in "${sources[@]}"; do
  [[ -d "$src" ]] || continue
  while IFS= read -r -d '' file; do
    rel="${file#"$src"/}"
    [[ -n "${files[$rel]:-}" ]] || files[$rel]="$file"
  done < <(find "$src" -type f -print0)
done
if ((${#files[@]} == 0)); then
  echo "no managed files for $id" >&2
  exit 1
fi

state="${XDG_STATE_HOME:-$HOME/.local/state}"
backup="$state/atomic-logbook/backup/$(date +%Y%m%d-%H%M%S)"
changed=0
skipped=0

while IFS= read -r -d '' rel; do
  file="${files[$rel]}"
  case "$rel" in
    etc/*) target="/$rel" ;;
    home/*) target="$HOME/${rel#home/}" ;;
    *)
      echo "ignored (neither etc/ nor home/): $rel" >&2
      continue
      ;;
  esac

  mode=644
  [[ -x "$file" ]] && mode=755

  if [[ -f "$target" ]] && cmp -s "$file" "$target" &&
    [[ "$(stat -Lc %a "$target")" == "$mode" ]]; then
    echo "same:    $target"
    continue
  fi

  # The noctalia files only hold deviations; bar and dock come from the image.
  # Without them the stock bar would show up.
  if [[ "$rel" == home/.config/noctalia/*.toml &&
    ! -f /etc/xdg/noctalia/config.toml ]]; then
    echo "skipped: $target (image has no /etc/xdg/noctalia/config.toml yet)"
    skipped=$((skipped + 1))
    continue
  fi

  changed=$((changed + 1))
  if [[ -e "$target" ]]; then
    echo "differs: $target"
    diff -u --label "system: $target" --label "repo: ${file#"$repo"/}" "$target" "$file" || true
  else
    echo "new:     $target"
  fi
  ((apply)) || continue

  if [[ -e "$target" ]]; then
    mkdir -p "$(dirname "$backup/$rel")"
    cp -p -- "$target" "$backup/$rel"
  fi
  if [[ "$rel" == etc/* ]]; then
    sudo install -D -m "$mode" -- "$file" "$target"
  else
    install -D -m "$mode" -- "$file" "$target"
  fi
  echo "written: $target"
done < <(printf '%s\0' "${!files[@]}" | sort -z)

echo
if ((apply)); then
  echo "$changed file(s) written, $skipped skipped."
  [[ -d "$backup" ]] && echo "backup: $backup"
  if ((changed)); then
    echo "Reload: swaymsg reload; kanshictl reload; noctalia msg config-reload"
  fi
else
  echo "$changed file(s) differ, $skipped skipped. Nothing changed; use --apply to install."
fi
