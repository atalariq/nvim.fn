# nvim.fn

One modular Lua Neovim distribution, packaged for Nix with [`mnw`](https://github.com/Gerg-L/mnw) and runnable anywhere via `scripts/link.sh`.

- **Unified Lua codebase (`config/nvim/`).** Core options, keymaps, autocommands, language packs, prose comfort, Wana theme, and external tool integrations live once in `config/nvim/lua/nvim_fn/`.
- **Modular Nix packaging (`nix/`).** `mnw` wraps Neovim 0.13 with build-time pack selection (`full` default, `minimal`, or per-pack overrides), treesitter grammars, and only `ripgrep`, `fd`, and `fzf` on `PATH` (closure `< 200 MiB`, cold startup `< 80 ms`).
- **Zero bundled toolchains.** `git`, language servers, formatters, linters, and external TUIs (`lazygit`, `diffbandit`, `wakatime-cli`, `rex`) come from the project devshell or host `PATH`.

## Prerequisites

- **Portable non-Nix:** Neovim 0.12+ (0.13 recommended for built-in `nvim.undotree` and `nvim.difftool`), plus `bash` and `git` for the installer.
- **Nix:** Nix with flakes; `nix develop` (or direnv) supplies `just`, `nixd`, and `nixfmt`.

## Nix

```nix
{
  inputs.nvim-fn.url = "github:atalariq/nvim.fn";
  inputs.nvim-fn.inputs.nixpkgs.follows = "nixpkgs";
}
```

```sh
nix run github:atalariq/nvim.fn#neovim -- --version
nix run github:atalariq/nvim.fn#minimal -- --version
# Iterate from a local checkout without rebuilding your system:
nix run .#neovim -- README.md
```

### Customizing packs & glyphs (`lib.mkEditor`)

```nix
nvim-fn.lib.${system}.mkEditor {
  preset = "full"; # or "minimal"
  nerdFont = false;
  packs = {
    web = true;
    rust = true;
    cpp = true;
    go = false;
    prose = true;
  };
  integrations = {
    rex = true;
    wakatime = true;
    git_tui = true;
  };
}
```

### Nix modules (`hjemModules`, `nixosModules`, `darwinModules`)

The flake exports composable modules under `programs.nvim-fn`:

- `hjemModules.default` (`hjemModules.nvim-fn`): installs the configured editor into `hjem.users.<user>.packages` and sets `EDITOR`/`VISUAL` when `setDefaultEditor` is enabled.
- `nixosModules.default` (`nixosModules.nvim-fn`): imports `hjemModules.default` and sets system `environment.variables`.
- `darwinModules.default` (`darwinModules.nvim-fn`): imports `hjemModules.default` and sets system `environment.variables`.

```nix
{
  imports = [ inputs.nvim-fn.nixosModules.default ];

  programs.nvim-fn = {
    enable = true;
    user = "alice";
    preset = "full"; # "full" (default) or "minimal"
    nerdFont = true;
    setDefaultEditor = true;
    # packs = { go = false; };
    # integrations = { wakatime = false; };
    # runtime = ./config/nvim; # live-editable checkout override
  };
}
```

### Language packs & project tooling

Tooling lives in the project or host `PATH` (Nix devshell, `mise`, container, or host). At first file open (`BufReadPre`/`BufNewFile`), `lua/nvim_fn/core/lsp.lua` aggregates enabled packs and enables only the servers whose binaries exist on `PATH`:

- **Web (`packs/web.lua`):** `vtsls` (`autoUseWorkspaceTsdk` for Effect-TS & project plugins), `astro`, `svelte`, `vue_ls`, `html`, `cssls`, `tailwindcss`, `emmet_ls`, `jsonls`, `biome`, `oxlint`, `eslint`; conditional `conform` chain (`biome` / `oxfmt` / `prettierd` / `prettier`).
- **Rust (`packs/rust.lua`):** `rust_analyzer` (`clippy`, `.direnv`/`target` excluded, non-blocking `lspmux` socket detection), `rustfmt`, `crates.nvim`.
- **C/C++ (`packs/cpp.lua`):** `clangd` (`--background-index`, `--clang-tidy`, `--header-insertion=iwyu`, `<leader>ch` switch source/header), `clang_format`, `neocmake`.
- **Go (`packs/go.lua`):** `gopls`, `goimports` + `gofumpt`, `golangci-lint`.
- **Prose (`packs/prose.lua`):** `marksman`, `tinymist`, `typstyle`, `render-markdown.nvim` (raw-first, `<leader>mr`), `typst-preview.nvim` (uses host `tinymist`, `<leader>mp`), `img-clip.nvim` (`<leader>p`), `<leader>uz` Zen mode, Markdown format-on-save disabled so prose never auto-reflows.

See [`docs/tooling.md`](docs/tooling.md) for the complete server/formatter/linter table.

### Manual-first completion

`blink.cmp` runs in **quiet manual mode** by default (`auto_show = false`, `ghost_text = false`) so manual coding stays distraction-free. Press `<C-Space>` whenever you want completion, or toggle auto-popup on/off with `<leader>uc`.

### External tool integrations

- **Rex (`integrations/runner.lua`):** When running inside Rex (`TERM_PROGRAM=rex` and `rex` on `PATH`), `:Lazygit` (`<leader>gg`), `:Diffbandit` (`<leader>gd`), and `<leader>tt`/`<leader>tv` open via `rex run` / `rex split`. Outside Rex, they fall back cleanly to native Neovim floating/split terminals.
- **Wakatime / Wakapi (`integrations/wakatime.lua`):** Pure-Lua async heartbeat calling host `wakatime-cli`; auto-activates only when `wakatime-cli` is on `PATH` and `~/.wakatime.cfg` exists.
- **Git & Diff:** `gitsigns.nvim` for hunks/blame, `:Lazygit` (`<leader>gg`), `:Diffbandit` (`<leader>gd`), and Neovim 0.13 built-in `nvim.difftool` (`<leader>gD`).

### Personal override layer

The packaged editor sets `NVIM_APPNAME=nvim-fn` and loads `user.lua` from `$NVIM_FN_USER/user.lua` or `~/.config/nvim-fn/user.lua` (with automatic fallback to legacy `~/.config/nvf/user.lua` if the new file does not exist yet).

```vim
:UserConfig        " open ~/.config/nvim-fn/user.lua, creating it on first use
:UserConfigReload  " re-run it in the current session
```

## Portable non-Nix

```sh
git clone https://github.com/atalariq/nvim.fn ~/nvim.fn
cd ~/nvim.fn
./scripts/link.sh --dry-run
./scripts/link.sh
```

`scripts/link.sh` links `config/nvim` to `$XDG_CONFIG_HOME/nvim` (or `~/.config/nvim`), backing up any existing file/directory to `<path>.pre-link.<UTC timestamp>` and refusing foreign symlinks.

- **Default (minimal):** Shared core Lua (`options`, `keymaps`, `autocmds`, `wana`, `lsp`, `buffers`, `yankref`, `zen`, `runner`, `wakatime`) + optional `nvim-treesitter` via `vim.pack`.
- **Full parity (opt-in):** Set `NVIM_FN_PACK=full` to install the full plugin suite via `vim.pack` (pinned in `config/nvim/nvim-pack-lock.json`).

## Theme

Both profiles ship the `wana` colorscheme (Dune Dark & Sietch Light, synced with `atalariq/wana`). It follows the terminal's background color or queries the desktop portal asynchronously (`busctl` + `SIGUSR1`) with zero startup blocking.

## Layout

```text
flake.nix                 mnw packages, checks, caches, and Nix modules
nix/
  package.nix             mnw wrapper and feature manifest generator
  packs/                  build-time plugin & grammar packs (core, web, rust, cpp, go, prose)
  modules/                hjem, nixos, and darwin modules (programs.nvim-fn)
config/nvim/              unified Lua distribution (used by both Nix and scripts/link.sh)
  init.lua
  colors/wana.lua
  snippets/
  after/{ftplugin,queries}/
  lua/nvim_fn/
    core/                 options, background, autocmds, keymaps, lsp, buffers, yankref, zen, cheatsheet
    packs/                base, web, rust, cpp, go, prose
    integrations/         runner (Rex + float), wakatime (async CLI)
    plugins/              lz.n lazy-loading specs
docs/                     keymaps.md, plugins.md, tooling.md
scripts/                  link.sh, check-public.sh
tests/                    editor-smoke.lua, start-smoke.sh, test_link.sh
```

## Commands

```sh
just link           # link config/nvim into $XDG_CONFIG_HOME/nvim
just unlink         # remove only the owned symlink
just fmt            # format Lua under config/nvim
just test           # installer contract tests
just check          # evaluate, format-check, portable + full + minimal smoke checks, start
just start          # start packaged editor in a throwaway home (nvim-fn + nvf fallback)
just build          # build .#neovim (full)
just build-minimal  # build .#minimal
just plugins        # list packaged plugins on the packpath
```

## License

MIT.
