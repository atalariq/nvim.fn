# Changelog

## Unreleased

### Architecture & Packaging
- **Migrated from `nvf` to [`mnw`](https://github.com/Gerg-L/mnw) + unified Lua (`config/nvim/lua/nvim_fn/`).** One modular Lua codebase now powers both Nix and portable non-Nix hosts, eliminating dual-profile drift and hidden framework defaults.
- **Modular build-time Nix packs (`nix/packs/`):** Added `preset` (`"full"` default, `"minimal"`), `packs` (`base`, `web`, `rust`, `cpp`, `go`, `prose`), and `integrations` (`rex`, `wakatime`, `git_tui`) to `lib.mkEditor` and `programs.nvim-fn`, plus `.#minimal` package output.
- **Closure & startup optimization:** Removed `pkgs.git` (386 MiB) and `lazygit` (23 MiB) from `extraBinPath` (relying on host `PATH`, bundling only `ripgrep`, `fd`, `fzf`) and stripped `typst-preview-nvim`'s hardcoded 320 MiB `tinymist` patch, cutting closure size from 511 MiB to `< 200 MiB`. Enabled `vim.loader.enable()`, made `busctl` and `lspmux` non-blocking, deferred `vim.lsp.enable` and Treesitter predicates, and lazy-loaded `quicker`, `dial`, `inc-rename`, `lazydev`, and `nvim-lint` (cold startup `< 80 ms`).
- **Cleaned binary caches:** Dropped `nvf.cachix.org` and unused `cache.numtide.com` from `flake.nix`; kept `cache.nixos.org`, `atalariq.cachix.org`, and `nix-community.cachix.org`.
- **Portable non-Nix full opt-in:** `scripts/link.sh` shares the exact same `config/nvim/` tree (minimal by default; set `NVIM_FN_PACK=full` for full plugin parity via `vim.pack`).
- **Personal layer:** Moved default `NVIM_APPNAME` to `nvim-fn` (`~/.config/nvim-fn/user.lua`) with automatic fallback to legacy `~/.config/nvf/user.lua`.

### Bug Fixes & Hygiene
- Fixed visual-only maps (`<`, `>`, `<C-a>`, `<C-x>`) no longer overwriting Normal mode (`>>`, `<<`, `<C-a>` now work reliably).
- Fixed `flash.nvim` (`s`) vs `mini.surround` collision by moving `mini.surround` to `gs*`.
- Fixed `timeoutlen = 300` no longer being overwritten to `500`.
- Fixed `conform.nvim` double-formatting on save (single-pass `format_on_save` only, skipping Markdown prose).
- Fixed `oil.nvim` handling `nvim .` / directory buffers with `netrwPlugin` disabled.
- Restored `<C-t>` to native tag-stack pop by replacing `toggleterm.nvim` with the Rex/float runner.
- Removed dead/redundant plugins: `project.nvim`, `mini.bufremove`, `blink.compat`, `mbbill/undotree` (replaced with built-in Neovim 0.13 `nvim.undotree`), `aerial.nvim`, and `toggleterm.nvim`.

### Tech Stacks, Prose & Integrations
- **Web:** Tuned `vtsls` (`autoUseWorkspaceTsdk` for Effect-TS & project TS plugins), added `astro`, `svelte`, `vue_ls`, `html`, `cssls`, `biome`, `oxlint`, `eslint`, conditional `biome`/`oxfmt`/`prettierd`/`prettier` formatting, and full Web Treesitter grammars.
- **Rust:** Tuned `rust_analyzer` (`clippy`, `.direnv`/`target` exclusions, non-blocking `lspmux` socket check) and added lazy `crates.nvim`.
- **C/C++:** Tuned `clangd` flags (`--background-index`, `--clang-tidy`, `--header-insertion=iwyu`), `<leader>ch` source/header switch, `clang_format`, `neocmake`, and `cmake`/`make`/`meson` grammars.
- **Go:** Added `goimports`/`gofumpt` formatting and `golangci-lint`.
- **Quiet manual completion:** `blink.cmp` defaults to `auto_show = false`, `ghost_text = false` (`<C-Space>` trigger, `<leader>uc` toggle).
- **Longform Markdown & Typst:** Enabled prose `wrap = true`, unified `spelllang = { "en", "id" }`, added zero-plugin `<leader>uz` Zen mode, wired `typst-preview.nvim` (using host `tinymist`, `<leader>mp`), and switched `render-markdown.nvim` to public default-off config (`<leader>mr`).
- **External tools:** Added Rex-first runner (`rex run`/`rex split` + native float fallback), `:Diffbandit` (`<leader>gd`), built-in `nvim.difftool` (`<leader>gD`), and pure-Lua async `wakatime-cli` heartbeat integration.
