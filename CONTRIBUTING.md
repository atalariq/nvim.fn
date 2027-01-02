# Contributing

Run `just check` before sending a change. It runs the installer tests,
evaluates the flake, checks Nix formatting, builds the portable, full, and
minimal smoke checks, and starts the editor in a throwaway home.

- **One Lua codebase:** All editor logic lives under `config/nvim/lua/nvim_fn/`.
  `nix/` only assembles `mnw` plugins, grammars, and feature manifests.
- **No bundled toolchains:** Language servers, formatters, linters, and external
  TUIs (`lazygit`, `diffbandit`, `wakatime-cli`, `rex`) reach the editor through
  `PATH` (see `docs/tooling.md`).
- **Pack modularity:** Add new languages as one Lua pack under
  `config/nvim/lua/nvim_fn/packs/` and one matching Nix pack under `nix/packs/`.
- **Personal changes** belong in `~/.config/nvim-fn/user.lua`, not in the repo.
- **Commit messages:** One intent per commit, conventional format, explain why.
- **Installer safety:** `scripts/link.sh` owns one destination and must pass
  `bash tests/test_link.sh`.
