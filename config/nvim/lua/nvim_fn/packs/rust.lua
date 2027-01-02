-- Rust pack: rust-analyzer (clippy, exclude .direnv/target, non-blocking lspmux check) + rustfmt.
local function lspmux_socket_present()
  if vim.fn.executable("lspmux") ~= 1 then
    return false
  end
  local runtime = vim.env.XDG_RUNTIME_DIR
  if not runtime or runtime == "" then
    return false
  end
  return vim.uv.fs_stat(runtime .. "/lspmux/lspmux.sock") ~= nil
    or vim.uv.fs_stat(runtime .. "/lspmux.sock") ~= nil
end

return {
  lsp = {
    rust_analyzer = {
      bin = "rust-analyzer",
      fallback = {
        cmd = { "rust-analyzer" },
        filetypes = { "rust" },
        root_markers = { "Cargo.toml", "rust-project.json", ".git" },
      },
      config = function()
        local base = {
          settings = {
            ["rust-analyzer"] = {
              cargo = { allFeatures = true },
              check = { command = "clippy" },
              procMacro = { enable = true },
              files = {
                excludeDirs = { ".direnv", ".git", "target", "node_modules" },
              },
            },
          },
        }
        if lspmux_socket_present() then
          base.cmd = { "lspmux", "client", "--server-path", "rust-analyzer" }
        end
        return base
      end,
    },
  },
  formatters = {
    rust = { "rustfmt" },
  },
}
