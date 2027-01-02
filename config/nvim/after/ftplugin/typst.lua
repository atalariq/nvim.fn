-- Longform Typst comfort settings and live preview toggle.
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.breakindent = true
vim.opt_local.spell = true
vim.opt_local.spelllang = { "en", "id" }
vim.opt_local.conceallevel = 2

vim.keymap.set("n", "<leader>mp", function()
  if vim.fn.exists(":TypstPreviewToggle") == 2 then
    vim.cmd.TypstPreviewToggle()
  else
    vim.notify("typst-preview.nvim is not loaded in this profile", vim.log.levels.INFO)
  end
end, { buffer = true, silent = true, desc = "Typst: toggle live preview" })
