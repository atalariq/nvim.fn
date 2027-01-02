-- C / C++ pack: clangd tuned flags + switch source/header + clang-format + neocmake.
local M = {}

function M.switch_source_header()
  local bufnr = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "clangd" })[1]
  if not client then
    vim.notify("clangd is not attached to this buffer", vim.log.levels.WARN)
    return
  end
  local params = vim.lsp.util.make_text_document_params(bufnr)
  client:request("textDocument/switchSourceHeader", params, function(err, result)
    if err then
      vim.notify("clangd switchSourceHeader: " .. tostring(err), vim.log.levels.ERROR)
      return
    end
    if not result or result == "" then
      vim.notify("No corresponding source/header file found", vim.log.levels.INFO)
      return
    end
    vim.cmd.edit(vim.uri_to_fname(result))
  end, bufnr)
end

M.lsp = {
  clangd = {
    bin = "clangd",
    fallback = {
      cmd = { "clangd" },
      filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
      root_markers = { "compile_commands.json", ".clangd", "CMakeLists.txt", "Makefile", ".git" },
    },
    config = {
      cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=iwyu",
        "--completion-style=detailed",
        "--function-arg-placeholders",
        "--fallback-style=llvm",
      },
    },
  },
  neocmake = {
    bin = "neocmakelsp",
  },
}

M.formatters = {
  c = { "clang_format" },
  cpp = { "clang_format" },
}

return M
