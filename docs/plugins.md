# Installed plugins

Snapshot of `.#neovim-full`. The minimal package (`.#neovim`) carries the same
set minus the full-profile entries marked below.

Regenerate after changing `modules/`:

```sh
pkg=$(nix build .#neovim-full --no-link --print-out-paths)
cfg=$(sed -n "s/.*packpath:prepend('\([^']*\)'.*/\1/p" "$pkg/bin/nvim")
ls "$cfg"/pack/mnw/start "$cfg"/pack/mnw/opt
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
| [blink-cmp-git](https://github.com/Kaiser-Yang/blink-cmp-git) | Git completion source |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | Snippet collection |
| [dial.nvim](https://github.com/monaqa/dial.nvim) | Increment/decrement with dates, hex, semver |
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
| [vim-fugitive](https://github.com/tpope/vim-fugitive) | `:Git` and the index UI |
| dotfiles-spell | Local data plugin: `en`/`id` spell files |

Full profile only:

| Plugin | Role |
|---|---|
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Highlighting and indent queries |
| nvim-treesitter-grammars | Parser bundle for the enabled languages |
| [nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) | Close and rename HTML tags |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | CLI linters for fish and yaml |
| [kitehost.nvim](https://github.com/selimacerbas/kitehost.nvim) | HTTP server used by mdkite |

## Lazy-loaded

| Plugin | Role |
|---|---|
| [blink.cmp](https://github.com/Saghen/blink.cmp) | Completion, snippets, signature help |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | Picker |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formatter runner (full only) |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim) | Lua LSP for the Neovim API (full only) |
| [aerial.nvim](https://github.com/stevearc/aerial.nvim) | Code outline |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Hunk signs, blame, inline preview |
| [hunk.nvim](https://github.com/julienvincent/hunk.nvim) | Side-by-side diff view |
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
| [img-clip.nvim](https://github.com/HakonHarnes/img-clip.nvim) | Paste images into Markdown and Typst |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | In-buffer Markdown rendering |
| [typst-preview.nvim](https://github.com/chomosuke/typst-preview.nvim) | Browser preview for Typst (full only) |
| [mdkite.nvim](https://github.com/selimacerbas/mdkite.nvim) | Browser preview for Markdown (full only) |

## Known overlaps

- `plenary-nvim` and `plenary.nvim` are two copies from different packaging
  paths: nvf passes both the nixpkgs package and mnw's LuaRocks build. They are
  not byte-identical. Both sit on the packpath and `require("plenary")`
  resolves to the first, so the versions can disagree. Worth reporting upstream
  rather than patching here.
- `hunk.nvim`, `gitsigns.nvim` and `vim-fugitive` all show diffs. Gitsigns owns
  inline hunks, fugitive owns the index, hunk owns the full-screen review.
- `quicker.nvim` and the quickfix list: quicker is the UI, quickfix is the data.
- `mdkite.nvim` and `render-markdown.nvim` both preview Markdown; one renders in
  the buffer, the other in a browser.
