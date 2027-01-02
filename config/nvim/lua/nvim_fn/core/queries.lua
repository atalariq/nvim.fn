-- Treesitter predicates shared by after/queries/ injection files.
-- Registered lazily on first TOML buffer so cold startup does not load vim.treesitter.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("nvim_fn_queries", { clear = true }),
  pattern = "toml",
  once = true,
  callback = function()
    require("vim.treesitter.query").add_predicate("is-mise?", function(_, _, bufnr, _)
      local path = vim.api.nvim_buf_get_name(tonumber(bufnr) or 0)
      local name = vim.fn.fnamemodify(path, ":t")
      return string.match(name, ".*mise.*%.toml$") ~= nil
    end, { force = true, all = false })
  end,
})
