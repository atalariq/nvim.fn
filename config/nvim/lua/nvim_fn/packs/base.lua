-- Base language pack: Lua, Nix, Bash, Python, SQL, TOML, YAML, Zig, PHP.
return {
  lsp = {
    lua_ls = {
      bin = "lua-language-server",
      fallback = {
        cmd = { "lua-language-server" },
        filetypes = { "lua" },
        root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
      },
      config = {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            workspace = { checkThirdParty = false },
            diagnostics = { globals = { "vim" } },
          },
        },
      },
    },
    nixd = {
      bin = "nixd",
      fallback = {
        cmd = { "nixd" },
        filetypes = { "nix" },
        root_markers = { "flake.nix", ".git" },
      },
    },
    bashls = {
      bin = "bash-language-server",
      fallback = {
        cmd = { "bash-language-server", "start" },
        filetypes = { "bash", "sh" },
        root_markers = { ".git" },
      },
    },
    basedpyright = {
      bin = "basedpyright-langserver",
      supersedes = { "pyright" },
      fallback = {
        cmd = { "basedpyright-langserver", "--stdio" },
        filetypes = { "python" },
        root_markers = { "pyproject.toml", "setup.py", ".git" },
      },
    },
    pyright = {
      bin = "pyright-langserver",
      fallback = {
        cmd = { "pyright-langserver", "--stdio" },
        filetypes = { "python" },
        root_markers = { "pyproject.toml", "setup.py", ".git" },
      },
    },
    sqls = { bin = "sqls" },
    tombi = { bin = "tombi" },
    yamlls = { bin = "yaml-language-server" },
    zls = { bin = "zls" },
    phpactor = { bin = "phpactor" },
  },
  formatters = {
    bash = { "shfmt" },
    lua = { "stylua" },
    nix = { "nixfmt" },
    python = { "ruff_format" },
    sh = { "shfmt" },
    toml = { "tombi" },
    yaml = { "prettierd", "prettier", stop_after_first = true },
  },
  linters = {
    bash = { "shellcheck" },
    lua = { "selene" },
    python = { "ruff" },
    sh = { "shellcheck" },
    yaml = { "yamllint" },
  },
}
