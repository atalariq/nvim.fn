-- Go pack: gopls + goimports/gofumpt + golangci-lint.
return {
  lsp = {
    gopls = {
      bin = "gopls",
      fallback = {
        cmd = { "gopls" },
        filetypes = { "go", "gomod", "gowork", "gotmpl" },
        root_markers = { "go.work", "go.mod", ".git" },
      },
      config = {
        settings = {
          gopls = {
            gofumpt = true,
            staticcheck = true,
            analyses = { unusedparams = true },
            hints = {
              assignVariableTypes = true,
              compositeLiteralFields = true,
              constantValues = true,
              functionTypeParameters = true,
              parameterNames = true,
              rangeVariableTypes = true,
            },
          },
        },
      },
    },
  },
  formatters = {
    go = { "goimports", "gofumpt" },
  },
  linters = {
    go = { "golangcilint" },
  },
}
