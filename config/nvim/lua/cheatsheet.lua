-- Floating keymap cheatsheet. Plugin-free for the portable profile.
local M = {}

local cheatsheet_win = nil
local cheatsheet_lines = {
  "# Neovim Keymaps (Portable)",
  "",
  "Leader: `<Space>`  |  Local leader: `\\`  |  Close: `q` or `<Esc>`",
  "",
  "## Insert",
  "- `jk` / `kj`          Leave insert mode",
  "- `<C-s>`              Save buffer",
  "",
  "## Find & Navigation",
  "- `<leader>ff`         Find file (`:find`)",
  "- `<leader>fg`         Grep and open quickfix",
  "- `<leader>fb` / `fo`  Buffers / old files",
  "- `<leader>fh` / `fk`  Help / keymaps",
  "- `<leader>fd` / `fD`  Document / workspace diagnostics",
  "- `<leader>fq`         Quickfix (`]q` / `[q` to navigate)",
  "",
  "## Files & Buffers",
  "- `<leader>e`          File explorer (`:edit .`)",
  "- `<leader>bn` / `bv`  New buffer / vertical split",
  "- `<leader>bd`         Close buffer (keep split)",
  "- `<Tab>` / `<S-Tab>`  Next / previous buffer",
  "- `<leader>w` / `q`    Save / quit",
  "- `<leader>ul`         Toggle diagnostic virtual lines / text",
  "- `<leader>uw`         Toggle line wrap",
  "- `<leader>cd`         Cd to project root",
  "",
  "## Movement & Editing",
  "- `<C-h/j/k/l>`        Move between windows",
  "- `<C-u>` / `<C-d>`    Half page up / down (centered)",
  "- `n` / `N`            Next / prev search (centered)",
  "- `<leader>yr` / `yR`  Yank path:line (with fenced text)",
  "",
  "## LSP, Terminal & Sessions",
  "- `gd` / `gD` / `gr`   Definition / declaration / references",
  "- `K`                  Hover",
  "- `<leader>ca` / `cr`  Code action / rename",
  "- `[d` / `]d`          Prev / next diagnostic",
  "- `<leader>tt`         Terminal",
  "- `<leader>ss` / `sl`  Save / load session",
  "- `<leader>?`          Toggle this cheatsheet (`:Cheatsheet`)",
}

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
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, cheatsheet_lines)
  vim.bo[buf].modifiable = false

  local max_line = 0
  for _, line in ipairs(cheatsheet_lines) do
    if #line > max_line then
      max_line = #line
    end
  end
  local width = math.min(math.max(max_line + 4, 52), math.max(vim.o.columns - 6, 20))
  local height = math.min(#cheatsheet_lines + 2, math.max(vim.o.lines - 6, 10))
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

vim.api.nvim_create_user_command("Cheatsheet", M.toggle, {
  desc = "Toggle floating keymap cheatsheet",
})

return M
