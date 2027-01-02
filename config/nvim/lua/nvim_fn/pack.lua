-- Portable non-Nix plugin bootstrap using Neovim 0.12+ native vim.pack.
--
-- Default (minimal): only installs nvim-treesitter when a parser compiler is
-- available (NVIM_NO_PACK=1 skips clones for offline/CI checks).
-- Opt-in full parity: set NVIM_FN_PACK=full to install the full plugin suite
-- via vim.pack, pinned in nvim-pack-lock.json.
local M = {}

local full_specs = {
  { src = "https://github.com/lumen-oss/lz.n" },
  { src = "https://github.com/horriblename/lzn-auto-require" },
  { src = "https://github.com/nvim-lua/plenary.nvim" },
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/rafamadriz/friendly-snippets" },
  { src = "https://github.com/Saghen/blink.cmp" },
  { src = "https://github.com/ibhagwan/fzf-lua" },
  { src = "https://github.com/stevearc/oil.nvim" },
  { src = "https://github.com/lewis6991/gitsigns.nvim" },
  { src = "https://github.com/stevearc/conform.nvim" },
  { src = "https://github.com/mfussenegger/nvim-lint" },
  { src = "https://github.com/folke/trouble.nvim" },
  { src = "https://github.com/stevearc/quicker.nvim" },
  { src = "https://github.com/folke/flash.nvim" },
  { src = "https://github.com/nvim-mini/mini.ai" },
  { src = "https://github.com/nvim-mini/mini.align" },
  { src = "https://github.com/nvim-mini/mini.bracketed" },
  { src = "https://github.com/nvim-mini/mini.icons" },
  { src = "https://github.com/nvim-mini/mini.move" },
  { src = "https://github.com/nvim-mini/mini.splitjoin" },
  { src = "https://github.com/nvim-mini/mini.statusline" },
  { src = "https://github.com/nvim-mini/mini.surround" },
  { src = "https://github.com/nvim-mini/mini.tabline" },
  { src = "https://github.com/Bekaboo/dropbar.nvim" },
  { src = "https://github.com/j-hui/fidget.nvim" },
  { src = "https://github.com/MagicDuck/grug-far.nvim" },
  { src = "https://github.com/ThePrimeagen/harpoon", version = "harpoon2" },
  { src = "https://github.com/windwp/nvim-autopairs" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-context" },
  { src = "https://github.com/windwp/nvim-ts-autotag" },
  { src = "https://github.com/folke/which-key.nvim" },
  { src = "https://github.com/monaqa/dial.nvim" },
  { src = "https://github.com/smjonas/inc-rename.nvim" },
  { src = "https://github.com/folke/lazydev.nvim" },
  { src = "https://github.com/saecki/crates.nvim" },
  { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
  { src = "https://github.com/chomosuke/typst-preview.nvim" },
  { src = "https://github.com/HakonHarnes/img-clip.nvim" },
}

local minimal_parsers = {
  "bash",
  "c",
  "cpp",
  "css",
  "fish",
  "go",
  "html",
  "javascript",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "nix",
  "python",
  "rust",
  "toml",
  "tsx",
  "typescript",
  "typst",
  "yaml",
}

function M.setup(cfg)
  local no_pack = vim.env.NVIM_NO_PACK == "1"
  local can_build = (not no_pack) and (vim.fn.executable("tree-sitter") == 1 or vim.fn.executable("cc") == 1)

  if not no_pack and cfg.full and vim.pack then
    vim.pack.add(full_specs)
  end

  if can_build and #vim.api.nvim_get_runtime_file("lua/nvim-treesitter/configs.lua", true) == 0 then
    vim.pack.add({
      { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "master" },
    })
  end

  if #vim.api.nvim_get_runtime_file("lua/nvim-treesitter/configs.lua", true) > 0 then
    require("nvim-treesitter.configs").setup({
      ensure_installed = minimal_parsers,
      auto_install = false,
      highlight = { enable = true },
      indent = { enable = true },
    })
  end
end

return M
