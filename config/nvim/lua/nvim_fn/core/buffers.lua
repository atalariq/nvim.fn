-- Smart buffer deletion: preserves window split layout and confirms before
-- discarding modified buffers. Single implementation (replaces mini.bufremove).
local M = {}

function M.delete(bufnr, force)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  if not force and vim.bo[bufnr].modified then
    local name = vim.api.nvim_buf_get_name(bufnr)
    local label = name ~= "" and vim.fn.fnamemodify(name, ":~:.") or "[No Name]"
    local choice = vim.fn.confirm(("Save changes to %q?"):format(label), "&Yes\n&No\n&Cancel", 3)
    if choice == 1 then
      local ok = pcall(vim.api.nvim_buf_call, bufnr, function()
        vim.cmd.write()
      end)
      if not ok or vim.bo[bufnr].modified then
        return
      end
    elseif choice == 2 then
      force = true
    else
      return
    end
  end

  local wins = vim.fn.win_findbuf(bufnr)
  if #wins > 0 then
    local replacement
    local alt = vim.fn.bufnr("#")
    if alt > 0 and alt ~= bufnr and vim.api.nvim_buf_is_valid(alt) and vim.bo[alt].buflisted then
      replacement = alt
    else
      for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if info.bufnr ~= bufnr and vim.api.nvim_buf_is_valid(info.bufnr) then
          replacement = info.bufnr
          break
        end
      end
    end
    if not replacement then
      replacement = vim.api.nvim_create_buf(true, false)
    end
    for _, win in ipairs(wins) do
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_set_buf(win, replacement)
      end
    end
  end

  if vim.api.nvim_buf_is_valid(bufnr) then
    pcall(vim.api.nvim_buf_delete, bufnr, { force = force or false })
  end
end

vim.api.nvim_create_user_command("Bdelete", function(opts)
  M.delete(0, opts.bang)
end, { bang = true, desc = "Close buffer while preserving window splits" })

return M
