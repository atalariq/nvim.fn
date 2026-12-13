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
[[ -d $home ]] || {
  printf 'missing home directory: %s\n' "$home" >&2
  exit 1
}
case "$home" in
  *$'\n'* | */../* | */..)
    printf 'refusing: HOME must not contain .. or a newline\n' >&2
    exit 1
    ;;
esac
home_real="$(cd -P -- "$home" && pwd -P)"

if [[ -n ${XDG_CONFIG_HOME:-} ]]; then
  case "$XDG_CONFIG_HOME" in
    *$'\n'* | */../* | */..)
      printf 'refusing: XDG_CONFIG_HOME must not contain .. or a newline\n' >&2
      exit 1
      ;;
  esac
fi

if [[ -n ${XDG_CONFIG_HOME:-} && $XDG_CONFIG_HOME != /* ]]; then
  printf 'XDG_CONFIG_HOME must be absolute: %s\n' "$XDG_CONFIG_HOME" >&2
  exit 1
fi

# An implicit ~/.config that resolves outside HOME is a redirect the user did
# not ask for. Require an explicit XDG_CONFIG_HOME there.
if [[ -z ${XDG_CONFIG_HOME:-} && -e $home/.config ]]; then
  config_parent_real="$(cd -P -- "$home/.config" 2>/dev/null && pwd -P || true)"
  if [[ -n $config_parent_real && $config_parent_real != "$home_real" && $config_parent_real != "$home_real"/* ]]; then
    printf 'refusing: ~/.config resolves outside HOME; set XDG_CONFIG_HOME explicitly\n' >&2
    exit 2
  fi
fi

# Resolve the destination through every existing parent symlink. The leaf is
# not followed; ownership is proved with readlink later.
resolve_destination() {
  local p="$1" dir base real
  dir="$(dirname -- "$p")"
  base="$(basename -- "$p")"
  while [[ ! -e $dir && ! -L $dir ]]; do
    base="$(basename -- "$dir")/$base"
    dir="$(dirname -- "$dir")"
    [[ $dir != "/" ]] || break
  done
  real="$(cd -P -- "$dir" 2>/dev/null && pwd -P)" || real="$dir"
  printf '%s/%s' "$real" "$base"
}

dst_real="$(resolve_destination "$dst")"
# readlink appends a newline; the sentinel keeps any newline that is part of
# the stored target, so ownership compares the exact bytes.
src_nl="$src"$'\n'

if [[ $mode == undo ]]; then
  current="$(readlink -- "$dst" 2>/dev/null; printf x)"
  current="${current%x}"
  if [[ -L $dst && $current == "$src_nl" ]]; then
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

[[ -d $src ]] || {
  printf 'missing source: %s\n' "$src" >&2
  exit 1
}
src_real="$(cd -P -- "$src" && pwd -P)"
root_real="$(cd -P -- "$root" && pwd -P)"

if [[ $dst_real == "$root_real" || $dst_real == "$root_real"/* || $root_real == "$dst_real"/* ]]; then
  printf 'refusing: destination is inside the checkout: %s\n' "$dst" >&2
  exit 2
fi
if [[ $dst_real == "$src_real" || $dst_real == "$src_real"/* || $src_real == "$dst_real"/* ]]; then
  printf 'refusing: destination overlaps the source: %s\n' "$dst" >&2
  exit 2
fi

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

if [[ -L $dst ]]; then
  current="$(readlink -- "$dst"; printf x)"
  current="${current%x}"
  if [[ $current == "$src_nl" ]]; then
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
  if [[ -e $backup || -L $backup ]]; then
    printf 'refusing: backup path appeared: %s\n' "$backup" >&2
    exit 2
  fi
  mv -n -- "$dst" "$backup"
  if [[ -e $dst || -L $dst ]]; then
    printf 'refusing: backup did not move %s\n' "$dst" >&2
    exit 1
  fi
  printf 'backed up %s -> %s\n' "$dst" "$backup"
fi
if [[ -e $dst || -L $dst ]]; then
  printf 'refusing: %s appeared before linking\n' "$dst" >&2
  exit 2
fi
ln -sn -- "$src" "$dst"
printf 'linked   %s -> %s\n' "$dst" "$src"
