-- Floating keymap cheatsheet (single source shared by Nix and portable profiles).
local M = {}

local cheatsheet_win = nil
local active_lines = {}

local function build_lines(cfg)
  if cfg.full then
    return {
      "# Neovim Keymaps (nvim.fn)",
      "",
      "Leader: `<Space>`  |  Local leader: `\\`  |  Close: `q` or `<Esc>`",
      "",
      "## Insert & Completion (Quiet Manual Mode)",
      "- `jk` / `kj`          Leave insert mode",
      "- `<C-s>`              Save buffer",
      "- `<C-Space>`          Trigger completion (`<leader>uc` toggles auto-popup)",
      "",
      "## Find (`<leader>f`)",
      "- `<leader><leader>`   Buffers",
      "- `<leader>ff` / `fg`  Find files / Live grep",
      "- `<leader>fw` / `fr`  Grep word / Resume search",
      "- `<leader>fb` / `fo`  Buffers / Old files",
      "- `<leader>fh` / `fk`  Help tags / Keymaps",
      "- `<leader>fd` / `fD`  Document / Workspace diagnostics",
      "- `<leader>fs` / `fq`  Document symbols / Quickfix",
      "",
      "## Files, Buffers & Editing",
      "- `<leader>e` / `E`    Oil explorer / Oil at file dir",
      "- `<leader>bn` / `bv`  New buffer / Vertical split",
      "- `<leader>bd` / `A-q` Close buffer (keep split)",
      "- `<Tab>` / `<S-Tab>`  Next / previous buffer",
      "- `s` / `S`            Flash jump / Treesitter select",
      "- `gsa/gsd/gsr`        Surround add / delete / replace (`mini.surround`)",
      "- `<leader>sr`         Search and replace (`grug-far`)",
      "- `<leader>yr` / `yR`  Yank `path:line` (with fenced text)",
      "",
      "## Code & LSP (`<leader>c` + Native 0.11+)",
      "- `gd` / `gD` / `K`    Definition / Declaration / Hover (`<C-t>` jumps back)",
      "- `grr` / `gri` / `grt` References / Implementations / Type def",
      "- `<leader>ca` / `cf`  Code action / Format buffer",
      "- `<leader>cr` / `cR`  Rename (preview / LSP)",
      "- `<leader>cs` / `ch`  Symbols (`trouble`) / Switch C/C++ header",
      "- `<leader>xx` / `xX`  Quickfix / Loclist (`quicker`)",
      "- `<leader>xd` / `xD`  Document / Workspace diagnostics (`trouble`)",
      "",
      "## Git (`<leader>g`), Harpoon (`<leader>h`) & Terminal (`<leader>t`)",
      "- `]h` / `[h`          Next / prev git hunk",
      "- `<leader>gp` / `gb`  Preview hunk inline / Blame buffer",
      "- `<leader>gg` / `gd`  Lazygit / Diffbandit (Rex pane or float)",
      "- `<leader>ha` / `hl`  Harpoon add / menu (`h1`..`h4` jump)",
      "- `<leader>tt/tv/tf`   Terminal (Rex split / vertical / float)",
      "",
      "## Toggles (`<leader>u`) & Prose (`<leader>m`)",
      "- `<leader>uc` / `uf`  Toggle auto-completion / Format-on-save",
      "- `<leader>ul` / `uw`  Toggle diag virtual lines / Wrap",
      "- `<leader>ud` / `uz`  Built-in Undotree / Zen writing mode",
      "- `<leader>mr` / `mp`  Markdown render / Typst live preview",
      "- `<leader>p`          Paste image (`img-clip`)",
      "- `<leader>ss` / `sl`  Save / load session   |   `<leader>?` Cheatsheet",
    }
  end

  return {
    "# Neovim Keymaps (Portable Minimal)",
    "",
    "Leader: `<Space>`  |  Local leader: `\\`  |  Close: `q` or `<Esc>`",
    "",
    "## Insert",
    "- `jk` / `kj`          Leave insert mode",
    "- `<C-s>`              Save buffer",
    "- `<C-Space>`          Manual LSP completion",
    "",
    "## Find & Navigation",
    "- `<leader>ff` / `fg`  `:find` / `:grep` to quickfix",
    "- `<leader>fb` / `fo`  Buffers / Old files",
    "- `<leader>fh` / `fk`  Help / Keymaps",
    "- `<leader>fd` / `fD`  Document / Workspace diagnostics",
    "- `<leader>fq`         Quickfix (`]q` / `[q` to navigate)",
    "",
    "## Files, Buffers & Toggles",
    "- `<leader>e`          File explorer (`:edit .`)",
    "- `<leader>bn` / `bv`  New buffer / Vertical split",
    "- `<leader>bd`         Close buffer (keep split)",
    "- `<Tab>` / `<S-Tab>`  Next / previous buffer",
    "- `<leader>ud` / `uz`  Built-in Undotree / Zen mode",
    "- `<leader>ul` / `uw`  Toggle diag virtual lines / Wrap",
    "- `<leader>cd`         Cd to project root",
    "- `<leader>yr` / `yR`  Yank `path:line` (with fenced text)",
    "",
    "## LSP, Git & Terminal",
    "- `gd` / `gD` / `K`    Definition / Declaration / Hover (`<C-t>` back)",
    "- `grr` / `gri` / `grt` References / Implementations / Type def",
    "- `<leader>ca` / `cr`  Code action / Rename",
    "- `[d` / `]d`          Prev / next diagnostic",
    "- `<leader>gg` / `gd`  Lazygit / Diffbandit (Rex or float)",
    "- `<leader>tt` / `tf`  Terminal (Rex split / float)",
    "- `<leader>ss` / `sl`  Save / load session   |   `<leader>?` Cheatsheet",
  }
end

function M.toggle()
  if cheatsheet_win and vim.api.nvim_win_is_valid(cheatsheet_win) then
    vim.api.nvim_win_close(cheatsheet_win, true)
    cheatsheet_win = nil
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "markdown"
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, active_lines)
  vim.bo[buf].modifiable = false

  local max_line = 0
  for _, line in ipairs(active_lines) do
    if #line > max_line then
      max_line = #line
    end
  end
  local width = math.min(math.max(max_line + 4, 54), math.max(vim.o.columns - 6, 20))
  local height = math.min(#active_lines + 2, math.max(vim.o.lines - 6, 10))
  local row = math.max(math.floor((vim.o.lines - height) / 2) - 1, 0)
  local col = math.max(math.floor((vim.o.columns - width) / 2), 0)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Cheatsheet ",
    title_pos = "center",
  })
  vim.wo[win].wrap = true
  vim.wo[win].cursorline = false
  cheatsheet_win = win

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
    if cheatsheet_win == win then
      cheatsheet_win = nil
    end
  end
  vim.keymap.set("n", "q", close, { buffer = buf, silent = true, nowait = true, desc = "Close cheatsheet" })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true, nowait = true, desc = "Close cheatsheet" })
end

function M.setup(cfg)
  active_lines = build_lines(cfg)
  vim.api.nvim_create_user_command("Cheatsheet", M.toggle, {
    desc = "Toggle floating keymap cheatsheet",
  })
end

return M
