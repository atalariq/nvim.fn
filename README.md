# nvim.fn

One Nix package and one portable Lua config.

- **Nix package.** `modules/` builds a single editor: Neovim, the UI plugins
  and treesitter grammars. It ships no language servers, formatters or
  linters; those come from the project. The closure is about 500 MiB.
- **Portable config.** `config/nvim/` is a small Lua profile for machines
  without Nix, built from Neovim's own features and `vim.pack`.

## Prerequisites

- Portable profile: Neovim 0.12 or newer, plus `bash` and `git` for the
  installer. No Nix, Python, or Node. Most distributions do not ship 0.12 yet;
  the [v0.12.7 release](https://github.com/neovim/neovim/releases/tag/v0.12.7)
  has a portable AppImage.
- Nix package: Nix with flakes; `nix develop` (or direnv) supplies `just` and
  `nixfmt`.

## Nix

```nix
{
  inputs.nvim-fn.url = "github:atalariq/nvim.fn";
  inputs.nvim-fn.inputs.nixpkgs.follows = "nixpkgs";
}
```

```sh
nix run github:atalariq/nvim.fn#neovim -- --version
# Or iterate directly from a local checkout without rebuilding your system:
nix run .#neovim -- README.md
```

The default package uses Nerd Font glyphs. A consumer that does not have one
can build its own variant:

```nix
nvim-fn.lib.${system}.mkEditor { nerdFont = false; }
```

### Nix modules (`hjemModules`, `nixosModules`, `darwinModules`)

The flake exports thin modules under `programs.nvim-fn`:

- `hjemModules.default` (`hjemModules.nvim-fn`): installs the configured editor
  package into `hjem.users.<user>.packages` and exports `EDITOR`/`VISUAL` in
  `hjem.users.<user>.environment.sessionVariables` when `setDefaultEditor` is
  enabled.
- `nixosModules.default` (`nixosModules.nvim-fn`): imports `hjemModules.default`
  and sets system `environment.variables` (`EDITOR`, `VISUAL`).
- `darwinModules.default` (`darwinModules.nvim-fn`): imports
  `hjemModules.default` and sets system `environment.variables` (`EDITOR`,
  `VISUAL`).

```nix
{
  imports = [ inputs.nvim-fn.nixosModules.default ];

  programs.nvim-fn = {
    enable = true;
    user = "alice";
    nerdFont = true; # default
    setDefaultEditor = true; # default
    # runtime = ./custom-runtime; # optional mkEditor runtime override
  };
}
```

### Tooling lives in the project

The package carries no LSP server, formatter or linter. At startup,
`config/nvim-fn/after/plugin/90-lsp-local.lua` enables a server only when its
binary is on `PATH`, using the definitions from `nvim-lspconfig`. `conform.nvim`
and `nvim-lint` run whatever the project provides and skip what is missing.

A devshell, mise, container or host can provide the binaries. See
[`docs/tooling.md`](docs/tooling.md) for the server table and examples.

### Personal layer

The package is a read-only store path, but it loads `user.lua` from
`$NVIM_FN_USER` (default: `~/.config/nvf`, because the wrapper sets
`NVIM_APPNAME=nvf`) after the Nix config. Options, extra keymaps, autocmds and
`vim.pack` plugins written there take effect on the next start with no rebuild.

```vim
:UserConfig        " open user.lua, creating it on first use
:UserConfigReload  " re-run it in the current session
```

The layer loads after the packaged mappings, so `vim.g.mapleader` cannot be
changed from it; the leader is a build-time value.

### Review loop

The editor is tuned for small edits and for reading an agent's patch:

| Key | Action |
|---|---|
| `<leader>yr` | Yank `path:line` (visual: `path:start-end`) |
| `<leader>yR` | Same, plus the selected lines in a fenced block |
| `<leader>gg` | lazygit at the repository root |
| `<leader>xx` | quickfix through quicker |
| `<leader>cr` | rename with an in-buffer preview |
| `<leader>ld` / `<leader>lr` | trouble diagnostics / references |

`<leader>yr` is the one that goes into an agent prompt: it names the file and
the lines so the agent reads the exact region.

## Portable minimal

```sh
git clone https://github.com/atalariq/nvim.fn ~/nvim.fn
cd ~/nvim.fn
./scripts/link.sh --dry-run
./scripts/link.sh
```

That links `config/nvim` to `$XDG_CONFIG_HOME/nvim`, or `~/.config/nvim` when
XDG is unset. An existing file or directory there is moved to
`<path>.pre-link.<UTC timestamp>`. `./scripts/link.sh --undo` removes only the link this script
owns and does not restore the backup. The installer refuses a foreign symlink, including a broken one, instead of
overwriting it. It links the whole `config/nvim` directory, including untracked
files; plugins install into `stdpath("data")` and never into the checkout. An implicit `~/.config` that resolves outside `$HOME` is refused; set
`XDG_CONFIG_HOME` explicitly to link elsewhere. Run it when nothing else is
changing `$XDG_CONFIG_HOME/nvim` or its parents.

What the profile uses without plugins:

- `vim.lsp` with inline server definitions; a server starts only when its
  binary is on `PATH`.
- `vim.lsp.completion` for insert-mode completion.
- Bundled treesitter parsers for lua, vim, markdown, c and query.
- `:find`, `:grep`, `:vimgrep`, `:copen`, `:terminal`, `:mksession`.
- Native diagnostics, inlay hints, folding and spell checking.

One plugin is installed through `vim.pack`, with its revision pinned in
`nvim-pack-lock.json`:

| Plugin | Why it is not built in |
|---|---|
| `nvim-treesitter` | Neovim bundles a few parsers; the rest need a grammar source |

Grammar builds need the `tree-sitter` CLI or a C compiler. Without either, the
plugin is skipped and the bundled parsers still work. The bundled `wana`
colorscheme (Dune Dark & Sietch Light) ships directly in `colors/wana.lua`, so
there is no external theme dependency.

```vim
:VimPackUpdate     " review plugin updates
```

## Theme

Both profiles use the `wana` colorscheme and follow the terminal between light
and dark, showing the terminal's background through the editor. If the terminal
does not report its background, Nvim asks the desktop portal instead (`busctl`,
not over SSH), and `pkill -USR1 nvim` makes it ask again. If neither answers,
Wana paints its own background. To turn transparency off, run
`vim.g.wana_transparent = false` and then `vim.cmd.colorscheme("wana")`, for
example from `user.lua`.

## Layout

```text
modules/              nvf kernel, options, commands, and mappings
config/nvim-fn/       nvf-only runtime overlays: snippets, markdown preview, LSP loader
config/nvim/          portable minimal profile + shared colorscheme, ftplugins, and queries
config/nvim/nvim-pack-lock.json
docs/plugins.md       installed plugins and their roles
docs/tooling.md       how project tooling reaches the editor
docs/keymaps.md       keymap reference
CHANGELOG.md          what changed
CONTRIBUTING.md       how to run the checks
scripts/link.sh       symlink installer with dry-run and undo
```

## Commands

```sh
just link          # link the portable profile into the Neovim config directory
just unlink        # remove only that link
just fmt           # format the portable Lua profile
just test          # installer contract tests
just check         # same proof as CI: tests, portable check, editor start
just start         # start the packaged editor in a temporary home
just build         # build the nvf editor as ./result
just plugins       # list packaged plugins on the packpath
```

## License

MIT.
