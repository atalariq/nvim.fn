-- Longform Markdown comfort settings and on-demand rendering controls.
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.breakindent = true
vim.opt_local.spell = true
vim.opt_local.spelllang = { "en", "id" }
vim.opt_local.conceallevel = 0

local function bmap(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { buffer = true, silent = true, desc = desc })
end

bmap("<leader>mr", function()
  if vim.bo.buftype ~= "" then
    return
  end
  local ok, rm = pcall(require, "render-markdown")
  if ok then
    rm.buf_toggle()
  else
    vim.notify("render-markdown.nvim is not loaded in this profile", vim.log.levels.INFO)
  end
end, "Markdown: toggle render")

bmap("<leader>mR", function()
  if vim.bo.buftype ~= "" then
    return
  end
  local ok, rm = pcall(require, "render-markdown")
  if ok then
    rm.preview()
  else
    vim.notify("render-markdown.nvim is not loaded in this profile", vim.log.levels.INFO)
  end
end, "Markdown: split preview")
