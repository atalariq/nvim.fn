-- Lightweight zero-plugin Zen/focus mode for longform Markdown & Typst writing.
local M = {}

local state = nil

function M.toggle()
  if state then
    if state.win and vim.api.nvim_win_is_valid(state.win) then
      vim.api.nvim_win_close(state.win, true)
    end
    vim.o.laststatus = state.laststatus
    vim.o.showtabline = state.showtabline
    state = nil
    return
  end

  local buf = vim.api.nvim_get_current_buf()
  local width = math.min(88, math.max(vim.o.columns - 8, 40))
  local height = math.max(vim.o.lines - 4, 12)
  local col = math.max(math.floor((vim.o.columns - width) / 2), 0)
  local row = math.max(math.floor((vim.o.lines - height) / 2) - 1, 0)

  state = {
    laststatus = vim.o.laststatus,
    showtabline = vim.o.showtabline,
  }
  vim.o.laststatus = 0
  vim.o.showtabline = 0

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "none",
  })
  vim.wo[win].wrap = true
  vim.wo[win].linebreak = true
  vim.wo[win].breakindent = true
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].cursorline = false
  state.win = win

  vim.api.nvim_create_autocmd("WinClosed", {
    pattern = tostring(win),
    once = true,
    callback = function()
      if state and state.win == win then
        vim.o.laststatus = state.laststatus
        vim.o.showtabline = state.showtabline
        state = nil
      end
    end,
  })
end

vim.api.nvim_create_user_command("ZenMode", M.toggle, { desc = "Toggle focused longform writing mode" })

return M
