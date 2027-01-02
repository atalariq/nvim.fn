-- nvim.fn root module: reads the Nix feature manifest (or portable defaults)
-- and initializes core, packs, integrations, plugins, and the personal user layer.
local M = {}

local function default_config()
  local env_pack = vim.env.NVIM_FN_PACK
  local full_portable = env_pack == "full"
  local default_packs = {
    base = true,
    web = true,
    rust = true,
    cpp = true,
    go = true,
    prose = true,
  }
  return {
    nix = false,
    preset = full_portable and "full" or "minimal",
    full = full_portable,
    nerd_font = vim.env.NVIM_NERD_FONT ~= "0",
    packs = default_packs,
    integrations = {
      rex = true,
      wakatime = true,
      git_tui = true,
    },
    snippets_path = vim.fn.stdpath("config") .. "/snippets",
  }
end

function M.config()
  if M._config then
    return M._config
  end
  local cfg = vim.tbl_deep_extend("force", default_config(), vim.g.nvim_fn or {})
  if cfg.nix then
    cfg.full = cfg.preset ~= "minimal"
  end
  M._config = cfg
  return cfg
end

function M.has_pack(name)
  local cfg = M.config()
  return cfg.packs and cfg.packs[name] == true
end

function M.has_integration(name)
  local cfg = M.config()
  return cfg.integrations and cfg.integrations[name] == true
end

function M.setup(opts)
  if M._initialized then
    return
  end
  M._initialized = true
  if opts then
    vim.g.nvim_fn = vim.tbl_deep_extend("force", vim.g.nvim_fn or {}, opts)
  end

  local cfg = M.config()
  vim.g.mapleader = " "
  vim.g.maplocalleader = "\\"
  vim.g.have_nerd_font = cfg.nerd_font

  -- Disable unused built-in Vimscript runtime plugins (saves ~15-25 ms at startup).
  for _, plugin in ipairs({
    "gzip",
    "tarPlugin",
    "zipPlugin",
    "tutor",
    "tohtml",
    "2html_plugin",
    "matchit",
  }) do
    vim.g["loaded_" .. plugin] = 1
  end
  if cfg.full then
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1
  end

  -- Core editor state (shared 1:1 between Nix and portable profiles).
  require("nvim_fn.core.options").setup(cfg)
  require("nvim_fn.core.queries")
  require("nvim_fn.core.buffers")
  require("nvim_fn.core.yankref")
  require("nvim_fn.core.zen")
  require("nvim_fn.core.cheatsheet").setup(cfg)
  require("nvim_fn.core.autocmds").setup(cfg)

  -- Language packs (aggregate LSP, formatter, linter, and ft helpers).
  local packs = require("nvim_fn.packs").setup(cfg)

  -- External tool integrations (Rex/native float runner, Lazygit, Diffbandit, Wakatime/Wakapi).
  require("nvim_fn.integrations.runner").setup(cfg)
  if M.has_integration("wakatime") then
    require("nvim_fn.integrations.wakatime").setup()
  end

  -- Portable non-Nix plugin bootstrap (minimal or NVIM_FN_PACK=full via vim.pack).
  if not cfg.nix then
    require("nvim_fn.pack").setup(cfg)
  end

  -- Full plugin suite (Nix mnw or portable NVIM_FN_PACK=full).
  if cfg.full then
    require("nvim_fn.plugins").setup(cfg, packs)
  end

  -- Keymaps and deferred LSP activation.
  require("nvim_fn.core.keymaps").setup(cfg)
  require("nvim_fn.core.lsp").setup(cfg, packs)

  -- Personal override layer (~/.config/nvim-fn/user.lua, fallback ~/.config/nvf/user.lua).
  require("nvim_fn.user").setup()
end

return M
