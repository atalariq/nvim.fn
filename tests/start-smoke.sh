#!/usr/bin/env bash
# Start the packaged editor in a throwaway home and assert both the primary
# (~/.config/nvim-fn/user.lua) and legacy (~/.config/nvf/user.lua) personal
# override lookups work with zero startup errors.
# Usage: tests/start-smoke.sh <command...>
set -euo pipefail

if (($# == 0)); then
  printf 'usage: %s <editor command...>\n' "$0" >&2
  exit 1
fi

cmd=("$@")

run_case() {
  local subdir="$1"
  local home log
  home="$(mktemp -d)"
  trap 'rm -rf "$home"' RETURN
  mkdir -p "$home/.config/$subdir"
  printf "vim.g.user_layer_loaded = '%s'\n" "$subdir" >"$home/.config/$subdir/user.lua"

  log="$home/start.log"
  env -u NVIM_FN_USER HOME="$home" XDG_CONFIG_HOME="$home/.config" \
    "${cmd[@]}" --headless \
    -c "lua assert(vim.g.user_layer_loaded == '$subdir', 'expected $subdir, got ' .. tostring(vim.g.user_layer_loaded))" \
    -c qall! 2>&1 | tee "$log"

  if grep -qE 'Error detected|E[0-9]+:' "$log"; then
    echo "startup errors found ($subdir)" >&2
    exit 1
  fi
}

run_case "nvim-fn"
run_case "nvf"
