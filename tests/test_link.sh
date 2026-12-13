#!/usr/bin/env bash
# Behaviour tests for scripts/link.sh. Each case uses a throwaway repo and
# home, so the real $HOME is never touched.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
script="$here/../scripts/link.sh"
failures=0
checks=0

pass() { checks=$((checks + 1)); }
fail() {
  checks=$((checks + 1))
  failures=$((failures + 1))
  printf 'FAIL: %s\n' "$1" >&2
}
check() { if eval "$2"; then pass; else fail "$1"; fi; }

setup() {
  case_dir="$(mktemp -d "${TMPDIR:-/tmp}/link-test.XXXXXX")"
  repo="$case_dir/repo"
  home="$case_dir/home"
  mkdir -p "$repo/scripts" "$repo/config/nvim" "$home"
  cp "$script" "$repo/scripts/link.sh"
  printf 'set number\n' >"$repo/config/nvim/init.lua"
  export HOME="$home"
  unset XDG_CONFIG_HOME
}

teardown() { rm -rf "$case_dir"; }

run() { (cd "$repo" && bash ./scripts/link.sh "$@"); }

case_fresh_link() {
  setup
  run >/dev/null
  check "fresh link created" '[[ -L $home/.config/nvim ]]'
  check "link points at the checkout" '[[ "$(readlink -- "$home/.config/nvim")" == "$repo/config/nvim" ]]'
  teardown
}

case_idempotent() {
  setup
  run >/dev/null
  out="$(run)"
  check "second run reports ok" '[[ $out == *"ok "* ]]'
  check "no duplicate link" '[[ "$(readlink -- "$home/.config/nvim")" == "$repo/config/nvim" ]]'
  teardown
}

case_backs_up_a_real_file() {
  setup
  mkdir -p "$home/.config"
  printf 'old\n' >"$home/.config/nvim"
  run >/dev/null
  check "new link exists" '[[ -L $home/.config/nvim ]]'
  # shellcheck disable=SC2034  # read by the eval in check()
  backup="$(find "$home/.config" -maxdepth 1 -name 'nvim.pre-link.*' -type f | head -1)"
  check "backup kept the old file" '[[ -f $backup ]]'
  check "backup content" 'grep -q old "$backup"'
  teardown
}

case_backs_up_a_real_directory() {
  setup
  mkdir -p "$home/.config/nvim"
  printf 'old\n' >"$home/.config/nvim/init.lua"
  run >/dev/null
  check "new link exists" '[[ -L $home/.config/nvim ]]'
  # shellcheck disable=SC2034  # read by the eval in check()
  backup="$(find "$home/.config" -maxdepth 1 -name 'nvim.pre-link.*' -type d | head -1)"
  check "backup kept the old directory" '[[ -f $backup/init.lua ]]'
  teardown
}

case_refuses_a_foreign_symlink() {
  setup
  mkdir -p "$home/.config" "$case_dir/elsewhere"
  ln -s "$case_dir/elsewhere" "$home/.config/nvim"
  if run >/dev/null 2>"$case_dir/err"; then fail "foreign symlink should fail"; else pass; fi
  check "foreign link untouched" '[[ "$(readlink -- "$home/.config/nvim")" == "$case_dir/elsewhere" ]]'
  check "refusal message" 'grep -q "refusing" "$case_dir/err"'
  teardown
}

case_refuses_a_broken_symlink() {
  setup
  mkdir -p "$home/.config"
  ln -s "$case_dir/missing" "$home/.config/nvim"
  if run >/dev/null 2>&1; then fail "broken symlink should fail"; else pass; fi
  check "broken link untouched" '[[ -L $home/.config/nvim ]]'
  teardown
}

case_undo_removes_only_owned_links() {
  setup
  run >/dev/null
  run --undo >/dev/null
  check "owned link removed" '[[ ! -e $home/.config/nvim && ! -L $home/.config/nvim ]]'
  mkdir -p "$case_dir/elsewhere"
  ln -s "$case_dir/elsewhere" "$home/.config/nvim"
  out="$(run --undo)"
  check "foreign link kept" '[[ -L $home/.config/nvim ]]'
  check "kept message" '[[ $out == *"kept"* ]]'
  teardown
}

case_dry_run_changes_nothing() {
  setup
  # shellcheck disable=SC2034  # read by the eval in check()
  out="$(run --dry-run)"
  check "dry run prints link" '[[ $out == *"link"* ]]'
  check "dry run creates nothing" '[[ ! -e $home/.config/nvim ]]'
  teardown
}

case_honours_xdg_config_home() {
  setup
  export XDG_CONFIG_HOME="$case_dir/xdg"
  run >/dev/null
  check "link under XDG_CONFIG_HOME" '[[ -L $case_dir/xdg/nvim ]]'
  check "nothing under ~/.config" '[[ ! -e $home/.config/nvim ]]'
  teardown
}

case_spaces_in_paths() {
  setup
  home="$case_dir/home with space"
  mkdir -p "$home"
  export HOME="$home"
  run >/dev/null
  check "space-containing home links" '[[ -L "$home/.config/nvim" ]]'
  teardown
}

case_missing_source_fails() {
  setup
  rm -rf "$repo/config/nvim"
  if run >/dev/null 2>&1; then fail "missing source should fail"; else pass; fi
  teardown
}

case_rejects_relative_xdg() {
  setup
  export XDG_CONFIG_HOME="relative"
  if run >/dev/null 2>&1; then fail "relative XDG should fail"; else pass; fi
  check "nothing created for relative XDG" '[[ ! -e $repo/relative ]]'
  teardown
}

case_rejects_source_overlap() {
  setup
  export XDG_CONFIG_HOME="$repo/config"
  if run >/dev/null 2>&1; then fail "source as destination should fail"; else pass; fi
  check "source untouched" '[[ -f $repo/config/nvim/init.lua && ! -L $repo/config/nvim ]]'
  teardown
}

case_rejects_checkout_overlap() {
  setup
  export XDG_CONFIG_HOME="$repo"
  if run >/dev/null 2>&1; then fail "checkout as destination should fail"; else pass; fi
  check "no link in the checkout" '[[ ! -e $repo/nvim ]]'
  teardown
}

case_rejects_dotdot_xdg() {
  setup
  export XDG_CONFIG_HOME="$case_dir/missing/../repo"
  if run >/dev/null 2>&1; then fail ".. in XDG should fail"; else pass; fi
  check "no link in the checkout" '[[ ! -e $repo/nvim ]]'
  teardown
}

case_rejects_indirect_source_overlap() {
  setup
  mkdir -p "$case_dir/alias"
  ln -s "$repo/config/nvim" "$case_dir/alias/src"
  export XDG_CONFIG_HOME="$case_dir/alias/src/new"
  if run >/dev/null 2>&1; then fail "indirect source overlap should fail"; else pass; fi
  check "nothing created inside the source" '[[ ! -e $repo/config/nvim/new ]]'
  teardown
}

case_rejects_default_config_escape() {
  setup
  mkdir -p "$case_dir/outside"
  ln -s "$case_dir/outside" "$home/.config"
  if run >/dev/null 2>&1; then fail "implicit external config should fail"; else pass; fi
  check "nothing written outside" '[[ -z "$(ls -A "$case_dir/outside")" ]]'
  # An explicit XDG selection is intentional and allowed.
  export XDG_CONFIG_HOME="$case_dir/outside"
  run >/dev/null
  check "explicit XDG links outside" '[[ -L $case_dir/outside/nvim ]]'
  teardown
}

case_undo_without_source() {
  setup
  run >/dev/null
  rm -rf "$repo/config/nvim"
  run --undo >/dev/null
  check "owned link removed without the source" '[[ ! -e $home/.config/nvim && ! -L $home/.config/nvim ]]'
  teardown
}

case_newline_foreign_link() {
  setup
  mkdir -p "$home/.config"
  ln -s "$repo/config/nvim"$'\n' "$home/.config/nvim"
  if run >/dev/null 2>&1; then fail "newline-suffixed foreign link should fail"; else pass; fi
  # shellcheck disable=SC2034  # read by the eval in check()
  out="$(run --undo)"
  check "newline-suffixed link kept" '[[ -L $home/.config/nvim ]]'
  check "kept message for newline link" '[[ $out == *"kept"* ]]'
  teardown
}

case_fresh_link
case_idempotent
case_backs_up_a_real_file
case_backs_up_a_real_directory
case_refuses_a_foreign_symlink
case_refuses_a_broken_symlink
case_undo_removes_only_owned_links
case_dry_run_changes_nothing
case_honours_xdg_config_home
case_spaces_in_paths
case_missing_source_fails
case_rejects_relative_xdg
case_rejects_source_overlap
case_rejects_checkout_overlap
case_rejects_dotdot_xdg
case_rejects_indirect_source_overlap
case_rejects_default_config_escape
case_undo_without_source
case_newline_foreign_link

printf '%d checks, %d failure(s)\n' "$checks" "$failures"
((failures == 0))
