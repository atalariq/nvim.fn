-- Language servers come from the project, not from this repository.
--
-- nvim-lspconfig supplies the definitions; this file enables a server only
-- when its binary is on PATH. A devshell, mise, or the host provides the
-- binary, so the Neovim package stays free of language toolchains.

local servers = {
  basedpyright = "basedpyright-langserver",
  bashls = "bash-language-server",
  clangd = "clangd",
  emmet_ls = "emmet-ls",
  gopls = "gopls",
  jsonls = "vscode-json-language-server",
  lua_ls = "lua-language-server",
  marksman = "marksman",
  nixd = "nixd",
  phpactor = "phpactor",
  pyright = "pyright-langserver",
  rust_analyzer = "rust-analyzer",
  sqls = "sqls",
  tailwindcss = "tailwindcss-language-server",
  texlab = "texlab",
  tinymist = "tinymist",
  tombi = "tombi",
  ts_ls = "typescript-language-server",
  vtsls = "vtsls",
  yamlls = "yaml-language-server",
  zls = "zls",
}

local function present(binary)
  return vim.fn.executable(binary) == 1
end

local function lspmux_ready()
  if not present("lspmux") then
    return false
  end
  local runtime = vim.env.XDG_RUNTIME_DIR
  if runtime and runtime ~= "" then
    if
      vim.uv.fs_stat(runtime .. "/lspmux/lspmux.sock")
      or vim.uv.fs_stat(runtime .. "/lspmux.sock")
    then
      return true
    end
  end
  local ok, res = pcall(function()
    return vim.system({ "lspmux", "status" }, { text = true }):wait(150)
  end)
  return ok and res ~= nil and res.code == 0
end

local enabled = {}
for name, binary in pairs(servers) do
  if present(binary) then
    enabled[#enabled + 1] = name
  end
end

-- Do not attach two servers to the same filetype.
local function drop(name)
  enabled = vim.tbl_filter(function(item)
    return item ~= name
  end, enabled)
end
if present("vtsls") then
  drop("ts_ls")
end
if present("basedpyright-langserver") then
  drop("pyright")
end

if present("rust-analyzer") and lspmux_ready() then
  vim.lsp.config("rust_analyzer", {
    cmd = { "lspmux", "client", "--server-path", "rust-analyzer" },
  })
end

if #enabled > 0 then
  vim.lsp.enable(enabled)
end
