#!/usr/bin/env bash
# Link config/nvim into the user's config directory without Nix.
#
#   ./scripts/link.sh              link config/nvim
#   ./scripts/link.sh --dry-run    print the plan; change nothing
#   ./scripts/link.sh --undo       remove the link if it points here
#
# Destination: $XDG_CONFIG_HOME/nvim, or ~/.config/nvim when XDG is unset.
# A real file or directory already there is moved to
# <path>.pre-link.<UTC timestamp>. --undo removes only the link this script
# owns; it does not restore a backup.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/config/nvim"
home="${HOME:-}"
config_home="${XDG_CONFIG_HOME:-$home/.config}"
dst="$config_home/nvim"
mode="link"
dry_run=0

usage() {
  sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-1}"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=1 ;;
    --undo) mode="undo" ;;
    -h | --help) usage 0 ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage 1
      ;;
  esac
  shift
done

[[ -n $home ]] || {
  printf 'HOME is not set\n' >&2
  exit 1
}
[[ -d $src ]] || {
  printf 'missing source: %s\n' "$src" >&2
  exit 1
}
[[ -d $home ]] || {
  printf 'missing home directory: %s\n' "$home" >&2
  exit 1
}

backup_path() {
  local base="$1" stamp candidate n
  stamp="$(date -u +%Y%m%dT%H%M%SZ)"
  candidate="$base.pre-link.$stamp"
  n=1
  while [[ -e $candidate || -L $candidate ]]; do
    n=$((n + 1))
    candidate="$base.pre-link.$stamp.$n"
  done
  printf '%s' "$candidate"
}

if [[ $mode == undo ]]; then
  if [[ -L $dst && "$(readlink -- "$dst")" == "$src" ]]; then
    if ((dry_run)); then
      printf 'remove   %s\n' "$dst"
    else
      rm -- "$dst"
      printf 'removed  %s\n' "$dst"
    fi
  elif [[ -e $dst || -L $dst ]]; then
    printf 'kept     %s (not a link this script owns)\n' "$dst"
  else
    printf 'nothing to do: %s does not exist\n' "$dst"
  fi
  exit 0
fi

if [[ -L $dst ]]; then
  current="$(readlink -- "$dst")"
  if [[ $current == "$src" ]]; then
    printf 'ok       %s\n' "$dst"
    exit 0
  fi
  printf 'refusing: %s is a symlink to %s\n' "$dst" "$current" >&2
  exit 2
fi

backup=""
if [[ -e $dst ]]; then
  backup="$(backup_path "$dst")"
fi

if ((dry_run)); then
  if [[ -n $backup ]]; then
    printf 'backup   %s -> %s\n' "$dst" "$backup"
  fi
  printf 'link     %s -> %s\n' "$dst" "$src"
  exit 0
fi

mkdir -p -- "$(dirname -- "$dst")"
if [[ -n $backup ]]; then
  mv -n -- "$dst" "$backup"
  printf 'backed up %s -> %s\n' "$dst" "$backup"
fi
ln -sn -- "$src" "$dst"
printf 'linked   %s -> %s\n' "$dst" "$src"
