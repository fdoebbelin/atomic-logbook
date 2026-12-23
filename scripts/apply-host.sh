#!/usr/bin/env bash
# Compare the managed files of this machine (hosts/<id>/files/) with the
# system and, with --apply, install them.
#
#   hosts/<id>/files/etc/...   -> /etc/...   (uses sudo)
#   hosts/<id>/files/home/...  -> $HOME/...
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

src="$repo/hosts/$id/files"
if [[ ! -d "$src" ]]; then
  echo "no managed files: hosts/$id/files" >&2
  exit 1
fi

state="${XDG_STATE_HOME:-$HOME/.local/state}"
backup="$state/atomic-logbook/backup/$(date +%Y%m%d-%H%M%S)"
changed=0
skipped=0

while IFS= read -r -d '' file; do
  rel="${file#"$src"/}"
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

  # The machine's noctalia file only holds deviations; bar and dock come from
  # the image. Without them the stock bar would show up.
  if [[ "$rel" == home/.config/noctalia/config.toml &&
    ! -f /etc/xdg/noctalia/config.toml ]]; then
    echo "skipped: $target (image has no /etc/xdg/noctalia/config.toml yet)"
    skipped=$((skipped + 1))
    continue
  fi

  changed=$((changed + 1))
  if [[ -e "$target" ]]; then
    echo "differs: $target"
    diff -u --label "system: $target" --label "repo: $rel" "$target" "$file" || true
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
done < <(find "$src" -type f -print0 | sort -z)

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
