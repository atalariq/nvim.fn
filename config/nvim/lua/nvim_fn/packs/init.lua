-- Language pack aggregator.
--
-- Each pack module under lua/nvim_fn/packs/<name>.lua returns:
--   { lsp = { ... }, formatters = { ... }, linters = { ... }, format_on_save_skip = { ... }, setup = fn }
local M = {}

local pack_order = { "base", "web", "rust", "cpp", "go", "prose" }

function M.setup(cfg)
  local aggregated = {
    lsp = {},
    formatters = {},
    linters = {},
    format_on_save_skip = {},
  }

  for _, name in ipairs(pack_order) do
    if cfg.packs and cfg.packs[name] then
      local ok, pack = pcall(require, "nvim_fn.packs." .. name)
      if ok and type(pack) == "table" then
        for server, spec in pairs(pack.lsp or {}) do
          aggregated.lsp[server] = spec
        end
        for ft, fmts in pairs(pack.formatters or {}) do
          aggregated.formatters[ft] = fmts
        end
        for ft, lnts in pairs(pack.linters or {}) do
          aggregated.linters[ft] = lnts
        end
        for ft, skip in pairs(pack.format_on_save_skip or {}) do
          aggregated.format_on_save_skip[ft] = skip
        end
        if type(pack.setup) == "function" then
          pack.setup(cfg)
        end
      end
    end
  end

  return aggregated
end

return M
