#!/usr/bin/env bash
# Start the packaged editor in a throwaway home and assert the personal layer
# loads through the default lookup. Usage: tests/start-smoke.sh <command...>
set -euo pipefail

if (($# == 0)); then
  printf 'usage: %s <editor command...>\n' "$0" >&2
  exit 1
fi

home="$(mktemp -d)"
trap 'rm -rf "$home"' EXIT
mkdir -p "$home/.config/nvf"
printf 'vim.g.user_layer_loaded = 1\n' >"$home/.config/nvf/user.lua"

log="$home/start.log"
# No NVIM_FN_USER: this tests the default stdpath("config") lookup.
env -u NVIM_FN_USER HOME="$home" XDG_CONFIG_HOME="$home/.config" \
  "$@" --headless \
  -c 'lua assert(vim.g.user_layer_loaded == 1)' \
  -c qall! 2>&1 | tee "$log"

if grep -qE 'Error detected|E[0-9]+:' "$log"; then
  echo 'startup errors found' >&2
  exit 1
fi
