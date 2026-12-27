-- File:line references for agent prompts and code review notes.
-- Shared between the portable profile and the packaged nvf editor.
local M = {}

function M.yank(first, last, with_text)
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    vim.notify("yank-ref: unnamed buffer", vim.log.levels.WARN)
    return
  end
  if first > last then
    first, last = last, first
  end
  local rel = vim.fn.fnamemodify(path, ":.")
  local ref = first == last and (rel .. ":" .. first) or (rel .. ":" .. first .. "-" .. last)
  local out = { ref }
  if with_text then
    local text = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
    local longest = 0
    for _, line in ipairs(text) do
      for run in line:gmatch("`+") do
        if #run > longest then
          longest = #run
        end
      end
    end
    local fence = string.rep("`", math.max(3, longest + 1))
    table.insert(out, "")
    table.insert(out, fence .. vim.bo.filetype)
    vim.list_extend(out, text)
    table.insert(out, fence)
  end
  local rendered = table.concat(out, "\n")
  pcall(vim.fn.setreg, "+", rendered)
  vim.fn.setreg('"', rendered)
  vim.notify("yanked " .. ref)
end

vim.api.nvim_create_user_command("YankRef", function(opts)
  M.yank(opts.line1, opts.line2, false)
end, { range = true, desc = "Yank path:line to the clipboard" })

vim.api.nvim_create_user_command("YankRefText", function(opts)
  M.yank(opts.line1, opts.line2, true)
end, { range = true, desc = "Yank path:line and the selected text" })

return M
