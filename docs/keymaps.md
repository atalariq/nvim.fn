# Keymaps

Leader is `Space`; local leader is `\`. This is a snapshot of
`modules/maps.nix` plus the mappings nvf sets up. `:map`, `:vmap` and
`<leader>fk` show the live state.

## Insert

| Key | Action |
|---|---|
| `jk`, `kj` | Leave insert mode |
| `<C-s>` | Save |

## Find

| Key | Action |
|---|---|
| `<leader><leader>` | Buffers |
| `<leader>ff` | Files |
| `<leader>fg` | Live grep |
| `<leader>fw` | Grep word under cursor |
| `<leader>fb` | Buffers |
| `<leader>fh` | Help tags |
| `<leader>fk` | Keymaps |
| `<leader>fo` | Old files |
| `<leader>fr` | Resume the last search |
| `<leader>fp` | All pickers |
| `<leader>ft` | Live grep over tags |
| `<leader>fd` | Document diagnostics |
| `<leader>fD` | Workspace diagnostics |
| `<leader>fq` | Quickfix |

## Files and buffers

| Key | Action |
|---|---|
| `<leader>e` | Oil file explorer |
| `<leader>E` | Oil in the file's directory (changes cwd) |
| `<leader>p` | Paste an image |
| `<leader>bn` | New buffer |
| `<leader>bv` | Vertical split |
| `<leader>bd` | Close buffer (keep split) |
| `<leader>?` | Floating keymap cheatsheet |
| `<leader>w` | Save |
| `<leader>q` | Quit |
| `<leader>xx` | Toggle quickfix (quicker) |
| `<leader>xX` | Toggle loclist |
| `<leader>sr` | Search and replace (grug-far) |
| `<leader>ud` | Undo history |
| `<leader>ul` | Toggle diagnostic virtual lines |
| `<Tab>` / `<S-Tab>` | Next / previous buffer |
| `<A-q>` / `<A-Q>` | Close buffer / force close |

## Movement and editing

| Key | Action |
|---|---|
| `j` / `k` | Screen line down / up (count keeps real lines) |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | Window left / down / up / right |
| `<C-u>` / `<C-d>` | Half page, centered |
| `n` / `N` | Next / previous search, centered |
| `Y` | Yank to end of line |
| `J` | Join and keep the cursor |
| `<C-s>` | Save |
| `<leader>uw` | Toggle wrap |
| `<leader>cd` | Change directory to the project root |
| `<leader>cr` | Rename with an in-buffer preview (inc-rename) |
| `<C-a>` / `<C-x>` | Increment / decrement |
| `g<C-a>` / `g<C-x>` | Increment / decrement a sequence |

## Review references

| Key | Action |
|---|---|
| `<leader>yr` | Yank `path:line` (visual: `path:start-end`) |
| `<leader>yR` | Same, plus the selected lines in a fenced block |

## Git

| Key | Action |
|---|---|
| `]h` / `[h` | Next / previous hunk |
| `<leader>hp` | Preview the hunk inline |
| `<leader>hB` | Blame the buffer |
| `<leader>gg` | lazygit at the repository root |

## LSP and diagnostics

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `<leader>ca` | Code action |
| `<leader>cR` | Rename through the LSP |
| `<leader>ld` | Trouble: document diagnostics |
| `<leader>lwd` | Trouble: workspace diagnostics |
| `<leader>lr` | Trouble: references |
| `<leader>xq` / `<leader>xl` | Trouble: quickfix / loclist |
| `<leader>xs` | Trouble: symbols |
| `<leader>o` | Aerial outline |
| `:TSContext` | Toggle the sticky treesitter context |

## Terminal and sessions

| Key | Action |
|---|---|
| `<leader>tt` | Horizontal terminal |
| `<leader>tv` | Vertical terminal |
| `<leader>tf` | Floating terminal |
| `<leader>ss` / `<leader>sl` | Save / load session |
