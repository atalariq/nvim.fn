# Installed Plugins

Snapshot of `.#neovim` (`preset = "full"`). All plugins are assembled via
[`mnw`](https://github.com/Gerg-L/mnw) from `nix/packs/` and configured in
[`config/nvim/lua/nvim_fn/plugins/init.lua`](../config/nvim/lua/nvim_fn/plugins/init.lua).
Run `just plugins` to inspect the live packpath.

## Started at launch (`start`)

| Plugin | Pack | Role |
| --- | --- | --- |
| `lz.n` + `lzn-auto-require` | core | Lazy-loading engine and `require()` hook |
| `plenary.nvim` | core | Dependency of `harpoon2` |
| `nvim-lspconfig` | core | Upstream LSP server definitions for `vim.lsp.config` |
| `nvim-treesitter` + grammars | core + packs | Syntax queries and per-pack parsers |
| `friendly-snippets` | core | Snippet library for `blink.cmp` |
| `oil.nvim` | core | Default file explorer (eager so `nvim .` bypasses netrw) |
| `mini.{ai,align,bracketed,icons,move,splitjoin,statusline,surround,tabline}` | core | Lightweight editing, icons, UI bars, `gs*` surround |
| `dotfiles-spell` | core | Compiled `en` / `id` spell dictionaries |

## Lazy-loaded (`opt`, managed by `lz.n`)

| Plugin | Pack | Trigger | Role |
| --- | --- | --- | --- |
| `blink.cmp` | core | `InsertEnter`, `CmdlineEnter` | Quiet manual completion (`<C-Space>`, `<leader>uc` toggle) |
| `fzf-lua` | core | `FzfLua`, `vim.ui.select` | Fuzzy picker |
| `conform.nvim` | core | `BufWritePre`, `ConformInfo` | Single-pass format-on-save (skips Markdown) |
| `nvim-lint` | core | `BufWritePost` | PATH-checked project linters |
| `gitsigns.nvim` | core | `BufReadPre`, `Gitsigns`, `]h`/`[h` | Inline hunks and git blame |
| `flash.nvim` | core | `s`, `S`, `r`, `R` | Label jumping |
| `trouble.nvim` | core | `Trouble`, `<leader>x*`/`<leader>cs` | Diagnostics, references, and symbol panel |
| `quicker.nvim` | core | `ft = qf`, `<leader>xx`/`<leader>xX` | Enhanced quickfix & loclist |
| `dropbar.nvim` | core | `BufReadPost` | Winbar breadcrumbs |
| `fidget.nvim` | core | `LspAttach` | LSP progress indicator |
| `nvim-treesitter-context` | core | `BufReadPost`, `TSContext` | Sticky scope header |
| `nvim-autopairs` | core | `InsertEnter` | Auto-closing brackets & quotes |
| `grug-far.nvim` | core | `GrugFar` | Project search & replace |
| `harpoon2` | core | `<leader>h*` | Pinned file list |
| `which-key.nvim` | core | `DeferredUIEnter` | Pending-key hints |
| `dial.nvim` | core | `<C-a>`, `<C-x>`, `g<C-a>`, `g<C-x>` | Smart increment/decrement |
| `inc-rename.nvim` | core | `IncRename`, `<leader>cr` | In-buffer LSP rename preview |
| `lazydev.nvim` | core | `ft = lua` | Neovim Lua API typing |
| `nvim-ts-autotag` | web | HTML/JSX/Astro/Svelte/Vue | Auto-close & rename tags |
| `crates.nvim` | rust | `BufRead Cargo.toml` | Cargo dependency versions & features |
| `render-markdown.nvim` | prose | `ft = markdown` | Opt-in in-buffer Markdown rendering (`<leader>mr`) |
| `typst-preview.nvim` | prose | `ft = typst` | Live Typst preview using host `tinymist` (`<leader>mp`) |
| `img-clip.nvim` | prose | `PasteImage` | Paste images into Markdown & Typst |

## Replaced with Built-ins / Removed

- `mbbill/undotree` → Neovim 0.13 built-in `nvim.undotree` (`<leader>ud`)
- `toggleterm.nvim` → Rex-first / native floating runner (`integrations/runner.lua`)
- `mini.bufremove` → `core/buffers.lua` (`:Bdelete`)
- `project.nvim` → native `vim.fs.root` (`<leader>cd`)
- `aerial.nvim` → `dropbar.nvim` + `trouble.nvim` symbols + `fzf-lua` symbols
- `blink.compat` → removed (zero `nvim-cmp` sources used)
