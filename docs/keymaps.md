# Keymaps

Leader is `Space`; local leader is `\`. All maps live in
[`config/nvim/lua/nvim_fn/core/keymaps.lua`](../config/nvim/lua/nvim_fn/core/keymaps.lua)
and [`config/nvim/lua/nvim_fn/plugins/init.lua`](../config/nvim/lua/nvim_fn/plugins/init.lua).
Run `:Cheatsheet` (`<leader>?`) or `<leader>fk` for the live view.

## Insert & Completion (Quiet Manual Mode)

| Key | Action |
| --- | --- |
| `jk`, `kj` | Leave insert mode |
| `<C-s>` | Save buffer |
| `<C-Space>` | Trigger completion (`blink.cmp` / native LSP) |
| `<leader>uc` | Toggle auto-popup completion on/off |

## Find (`<leader>f`)

| Key | Action |
| --- | --- |
| `<leader><leader>` / `<leader>fb` | Buffers |
| `<leader>ff` | Find files (`fzf-lua` or `:find`) |
| `<leader>fg` | Live grep (`fzf-lua` or `:grep`) |
| `<leader>fw` | Grep word under cursor |
| `<leader>fr` | Resume last search |
| `<leader>fo` | Old files |
| `<leader>fh` / `<leader>fk` | Help tags / Keymaps |
| `<leader>fp` | All pickers |
| `<leader>fs` / `<leader>fS` | Document / Workspace LSP symbols |
| `<leader>fd` / `<leader>fD` | Document / Workspace diagnostics |
| `<leader>fq` | Quickfix picker |

## Files, Buffers & Movement

| Key | Action |
| --- | --- |
| `<leader>e` / `<leader>E` | Oil file explorer / Oil at file directory |
| `<leader>bn` / `<leader>bv` | New buffer / Vertical split |
| `<leader>bd` / `<A-q>` / `<A-Q>` | Close buffer keeping split / Force close |
| `<Tab>` / `<S-Tab>` | Next / Previous buffer |
| `<leader>w` / `<leader>q` | Save / Quit |
| `<leader>cd` | Change cwd to project root |
| `<leader>sr` | Project search & replace (`grug-far`) |
| `j` / `k` | Screen line down / up (with count: real lines) |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | Window left / down / up / right |
| `<C-u>` / `<C-d>` | Half page up / down, centered |
| `n` / `N` | Next / Previous search, centered |
| `s` / `S` | Flash jump / Flash Treesitter select |
| `gsa` / `gsd` / `gsr` / `gsf` / `gsh` | Surround add / delete / replace / find / highlight (`mini.surround`) |
| `<C-a>` / `<C-x>` / `g<C-a>` / `g<C-x>` | Increment / decrement (`dial.nvim`, Normal & Visual) |
| `<` / `>` (Visual) | Indent keeping selection (`>>`/`<<` intact in Normal) |

## Code, LSP & Diagnostics (`<leader>c`, `<leader>x` + Native 0.11+)

| Key | Action |
| --- | --- |
| `gd` / `gD` / `K` | Definition / Declaration / Hover (`<C-t>` jumps back) |
| `grr` / `gri` / `grt` / `grn` / `gra` | Native Neovim LSP references / impl / type def / rename / code action |
| `[d` / `]d` | Native previous / next diagnostic |
| `<leader>ca` | Code action |
| `<leader>cf` | Format buffer (`conform` / LSP fallback) |
| `<leader>cr` / `<leader>cR` | Rename with preview (`inc-rename`) / LSP rename |
| `<leader>cs` | Document symbols (`trouble`) |
| `<leader>ch` | Switch C/C++ source & header (`clangd`) |
| `<leader>xx` / `<leader>xX` | Toggle quickfix / loclist (`quicker`) |
| `<leader>xd` / `<leader>xD` | Document / Workspace diagnostics (`trouble`) |
| `<leader>xr` / `<leader>xq` / `<leader>xl` | Trouble references / quickfix / loclist |

## Git & Diff (`<leader>g`)

| Key | Action |
| --- | --- |
| `]h` / `[h` | Next / Previous git hunk |
| `<leader>gp` | Preview hunk inline |
| `<leader>gb` / `<leader>gl` | Blame buffer / Blame line |
| `<leader>gs` / `<leader>gr` / `<leader>gS` / `<leader>gu` | Stage / Reset hunk / Stage buffer / Undo stage |
| `<leader>gg` | `:Lazygit` at repo root (Rex window or float) |
| `<leader>gd` | `:Diffbandit` at repo root (Rex window or float) |
| `<leader>gD` | Load built-in Neovim 0.13 `nvim.difftool` |

## Harpoon (`<leader>h`), Terminal (`<leader>t`) & Sessions (`<leader>s`)

| Key | Action |
| --- | --- |
| `<leader>ha` / `<leader>hl` | Add file / Toggle Harpoon menu |
| `<leader>h1`..`<leader>h4` | Jump to Harpoon mark 1–4 |
| `<leader>tt` / `<leader>tv` / `<leader>tf` | Terminal horizontal (Rex/split) / vertical (Rex/split) / float |
| `<leader>ss` / `<leader>sl` | Save / Load session |
| `<leader>yr` / `<leader>yR` | Yank `path:line` / `path:range` (+ fenced text) |

## Toggles (`<leader>u`) & Prose (`<leader>m`)

| Key | Action |
| --- | --- |
| `<leader>uc` | Toggle `blink.cmp` auto-popup |
| `<leader>uf` / `<leader>uF` | Toggle format-on-save (global / buffer) |
| `<leader>ul` | Toggle diagnostic virtual lines vs virtual text |
| `<leader>uw` | Toggle line wrap |
| `<leader>ud` | Toggle built-in `nvim.undotree` |
| `<leader>uz` | Toggle zero-plugin Zen writing mode |
| `<leader>mr` / `<leader>mR` | Markdown toggle render / split preview |
| `<leader>mp` | Typst live preview toggle (`typst-preview.nvim`) |
| `<leader>p` | Paste image (`img-clip.nvim`) |
| `<leader>?` | Floating keymap cheatsheet |
