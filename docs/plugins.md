# Installed plugins

Snapshot of `.#neovim`. The package ships Neovim, the plugins below and the
treesitter grammars. It ships no language servers, formatters or linters; those
come from the project (see `docs/tooling.md`).

Compare the package directory names with these tables after changing `modules/`:

```sh
just plugins
```

## Started at launch

| Plugin | Role |
|---|---|
| [lz.n](https://github.com/lumen-oss/lz.n) | Lazy-loading library nvf builds on |
| [lzn-auto-require](https://github.com/horriblename/lzn-auto-require) | `require` hook for opt plugins |
| [rtp.nvim](https://github.com/nvim-neorocks/rtp.nvim) | Sources `plugin`/`ftdetect` from the runtimepath |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | Lua utility library |
| [nui.nvim](https://github.com/MunifTanjim/nui.nvim) | UI components for aerial and which-key |
| [blink.compat](https://github.com/Saghen/blink.compat) | nvim-cmp source shim for blink.cmp |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | Snippet collection |
| [dial.nvim](https://github.com/monaqa/dial.nvim) | Increment/decrement with dates, hex, semver |
| [inc-rename.nvim](https://github.com/smjonas/inc-rename.nvim) | Rename with an in-buffer preview |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim) | Lua LSP for the Neovim API |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Server definitions for the PATH-based loader |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | Runs the project's linters |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Highlighting and indent queries |
| nvim-treesitter-grammars | Parser bundle for the enabled languages |
| [mini.ai](https://github.com/nvim-mini/mini.ai) | Better `a`/`i` text objects |
| [mini.align](https://github.com/nvim-mini/mini.align) | Align text interactively |
| [mini.bracketed](https://github.com/nvim-mini/mini.bracketed) | `]`/`[` motions for buffers, comments, diagnostics |
| [mini.bufremove](https://github.com/nvim-mini/mini.bufremove) | Delete a buffer without closing the window |
| [mini.icons](https://github.com/nvim-mini/mini.icons) | File and filetype icons |
| [mini.move](https://github.com/nvim-mini/mini.move) | Move lines and selections |
| [mini.splitjoin](https://github.com/nvim-mini/mini.splitjoin) | Split and join argument lists |
| [mini.statusline](https://github.com/nvim-mini/mini.statusline) | Statusline |
| [mini.surround](https://github.com/nvim-mini/mini.surround) | `sa`/`sd`/`sr` surround |
| [mini.tabline](https://github.com/nvim-mini/mini.tabline) | Tabline |
| [project.nvim](https://github.com/DrKJeff16/project.nvim) | Project root detection |
| dotfiles-spell | Local data plugin: `en`/`id` spell files |

## Lazy-loaded

| Plugin | Role |
|---|---|
| [blink.cmp](https://github.com/Saghen/blink.cmp) | Completion, snippets, signature help |
| [dropbar.nvim](https://github.com/Bekaboo/dropbar.nvim) | Breadcrumbs in the winbar |
| [fidget.nvim](https://github.com/j-hui/fidget.nvim) | LSP progress in the corner |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | Diagnostics, references and symbols panel |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | Picker |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Runs the project's formatters |
| [aerial.nvim](https://github.com/stevearc/aerial.nvim) | Code outline |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Hunk signs, blame, inline preview |
| [nvim-treesitter-context](https://github.com/nvim-treesitter/nvim-treesitter-context) | Keep the enclosing function or block in view |
| [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim) | Project search and replace |
| [harpoon](https://github.com/ThePrimeagen/harpoon) | Pinned file list |
| [flash.nvim](https://github.com/folke/flash.nvim) | Label jumping |
| [oil.nvim](https://github.com/stevearc/oil.nvim) | Editable file explorer |
| [quicker.nvim](https://github.com/stevearc/quicker.nvim) | Better quickfix window |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Pending-key hints |
| [nvim-autopairs](https://github.com/windwp/nvim-autopairs) | Close brackets and quotes |
| [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) | Terminal windows |
| [undotree](https://github.com/mbbill/undotree) | Undo history |
| [guess-indent.nvim](https://github.com/NMAC427/guess-indent.nvim) | Detect indentation |
| [img-clip.nvim](https://github.com/HakonHarnes/img-clip.nvim) | Paste images into Markdown |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | In-buffer Markdown rendering |

## Known overlaps

- `gitsigns.nvim` owns inline hunks and blame. Diff review, staging and commit
  happen in `lazygit`, an external CLI opened with `<leader>gg`; it is not a
  plugin and adds nothing to startup.
- `quicker.nvim` sits on `<leader>xx` and `<leader>xX`; trouble's quickfix
  mappings use `<leader>xq` and `<leader>xl`. Keeping quicker off the bare
  `<leader>x` prefix avoids the 300 ms timeout on every press.
- `conform.nvim` and `nvim-lint` are runners. They execute whatever the project
  puts on PATH and skip what is missing.
