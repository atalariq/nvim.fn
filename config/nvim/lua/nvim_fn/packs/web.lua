-- Web pack: Next.js, TanStack, Astro, Elysia, React, Vue, Svelte, Tailwind, Effect, HTML/CSS/JSON.
local function has_project_file(bufnr, names)
  local path = vim.api.nvim_buf_get_name(bufnr)
  local dir = path ~= "" and vim.fs.dirname(path) or vim.fn.getcwd()
  return vim.fs.find(names, { path = dir, upward = true, limit = 1 })[1] ~= nil
end

local function web_formatter(bufnr)
  if vim.fn.executable("biome") == 1 and has_project_file(bufnr, { "biome.json", "biome.jsonc" }) then
    return { "biome" }
  end
  if vim.fn.executable("oxfmt") == 1 and has_project_file(bufnr, { ".oxfmtrc.json", "oxfmt.json" }) then
    return { "oxfmt" }
  end
  return { "prettierd", "prettier", stop_after_first = true }
end

local function web_linter()
  -- nvim-lint checks executable availability per buffer; prefer biome/oxlint/eslint if present.
  return { "biomejs", "oxlint", "eslint_d", "eslint" }
end

return {
  lsp = {
    vtsls = {
      bin = "vtsls",
      supersedes = { "ts_ls" },
      fallback = {
        cmd = { "vtsls", "--stdio" },
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
      },
      config = {
        settings = {
          complete_function_calls = true,
          vtsls = {
            enableMoveToFileCodeAction = true,
            -- Picks up project-local TypeScript & plugins like @effect/language-service automatically.
            autoUseWorkspaceTsdk = true,
            experimental = {
              completion = {
                enableServerSideFuzzyMatch = true,
              },
            },
          },
          typescript = {
            updateImportsOnFileMove = { enabled = "always" },
            suggest = { completeFunctionCalls = true },
            inlayHints = {
              enumMemberValues = { enabled = true },
              functionLikeReturnTypes = { enabled = true },
              parameterNames = { enabled = "literals" },
              parameterTypes = { enabled = true },
              propertyDeclarationTypes = { enabled = true },
              variableTypes = { enabled = false },
            },
          },
          javascript = {
            updateImportsOnFileMove = { enabled = "always" },
          },
        },
      },
    },
    ts_ls = {
      bin = "typescript-language-server",
    },
    astro = {
      bin = "astro-ls",
    },
    svelte = {
      bin = "svelteserver",
    },
    vue_ls = {
      bin = "vue-language-server",
    },
    html = {
      bin = "vscode-html-language-server",
    },
    cssls = {
      bin = "vscode-css-language-server",
    },
    tailwindcss = {
      bin = "tailwindcss-language-server",
    },
    emmet_ls = {
      bin = "emmet-ls",
    },
    jsonls = {
      bin = "vscode-json-language-server",
    },
    biome = {
      bin = "biome",
    },
    eslint = {
      bin = "vscode-eslint-language-server",
    },
    oxlint = {
      bin = "oxlint",
    },
  },
  formatters = {
    astro = web_formatter,
    css = web_formatter,
    html = web_formatter,
    javascript = web_formatter,
    javascriptreact = web_formatter,
    json = web_formatter,
    jsonc = web_formatter,
    scss = web_formatter,
    svelte = web_formatter,
    typescript = web_formatter,
    typescriptreact = web_formatter,
    vue = web_formatter,
  },
  linters = {
    javascript = web_linter(),
    javascriptreact = web_linter(),
    typescript = web_linter(),
    typescriptreact = web_linter(),
  },
}
