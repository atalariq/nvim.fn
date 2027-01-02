-- Unified entry point for both Nix (mnw) and portable (scripts/link.sh) profiles.
-- Requires Neovim 0.12+ (vim.pack, vim.lsp.config/enable, vim.hl, built-in nvim.undotree).

if vim.loader then
  vim.loader.enable()
end

require("nvim_fn").setup()
