-- Deferred PATH-based LSP loader aggregating all enabled language packs.
--
-- Deferred to the first BufReadPre/BufNewFile so cold startup pays 0 ms for
-- loading vim.lsp or nvim-lspconfig. Works with nvim-lspconfig (full mode) and
-- without it (portable minimal mode) via inline fallback cmd/filetypes/roots.
local M = {}

local function present(bin)
  return bin ~= nil and vim.fn.executable(bin) == 1
end

local function activate_servers(cfg, packs)
  if M._activated then
    return
  end
  M._activated = true

  -- Capabilities: blink.cmp extends capabilities when loaded; register snippet support upfront.
  if cfg.full then
    local ok, blink = pcall(require, "blink.cmp")
    if ok and blink.get_lsp_capabilities then
      vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() })
    end
  end

  local enabled = {}
  local specs = packs.lsp or {}

  -- Precedence pairs: if the preferred server binary is present, skip the fallback.
  local suppressed = {}
  for name, spec in pairs(specs) do
    if spec.supersedes and present(spec.bin) then
      for _, other in ipairs(spec.supersedes) do
        suppressed[other] = true
      end
    end
  end

  for name, spec in pairs(specs) do
    if not suppressed[name] and present(spec.bin) then
      local server_cfg = type(spec.config) == "function" and spec.config(cfg) or spec.config
      if not cfg.full and spec.fallback then
        server_cfg = vim.tbl_deep_extend("force", spec.fallback, server_cfg or {})
      end
      if server_cfg and next(server_cfg) ~= nil then
        vim.lsp.config(name, server_cfg)
      end
      enabled[#enabled + 1] = name
    end
  end

  if #enabled > 0 then
    vim.lsp.enable(enabled)
  end
end

function M.setup(cfg, packs)
  local group = vim.api.nvim_create_augroup("nvim_fn_lsp", { clear = true })

  -- Defer server registration until an actual file buffer is opened.
  vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
    group = group,
    once = true,
    callback = function()
      activate_servers(cfg, packs)
    end,
  })

  -- Buffer-local LSP keymaps (complements Neovim 0.11+ native grr/gri/grt/grn/gra/K/[d/]d).
  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(ev)
      local function bmap(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
      end
      bmap("gd", vim.lsp.buf.definition, "Go to definition")
      bmap("gD", vim.lsp.buf.declaration, "Go to declaration")
      bmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
      bmap("<leader>cR", vim.lsp.buf.rename, "Rename symbol (LSP)")
      if not cfg.full then
        bmap("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/completion") then
          -- Quiet manual completion in portable minimal mode (trigger with <C-x><C-o> or <C-Space>).
          vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
        end
      end
    end,
  })
end

return M
