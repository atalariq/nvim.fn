-- Treesitter predicates shared by the after/queries files.
--
-- after/queries/toml/injections.scm uses #is-mise? to decide whether a `run`
-- string belongs to a mise.toml. The packaged profile registers the same
-- predicate in modules/commands.nix; the portable profile needs its own copy.

require("vim.treesitter.query").add_predicate("is-mise?", function(_, _, bufnr, _)
  local path = vim.api.nvim_buf_get_name(tonumber(bufnr) or 0)
  local name = vim.fn.fnamemodify(path, ":t")
  return string.match(name, ".*mise.*%.toml$") ~= nil
end, { force = true, all = false })
