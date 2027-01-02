-- Core editor options, diagnostics, and Wana colorscheme initialization.
local M = {}

function M.setup(cfg)
  local opt = vim.opt

  -- Search and completion.
  opt.ignorecase = true
  opt.smartcase = true
  opt.hlsearch = false
  opt.incsearch = true
  opt.completeopt = "menu,menuone,noselect"
  opt.pumheight = 10
  opt.path:append("**")
  opt.wildignore:append({ "*/.git/*", "*/node_modules/*", "*/.direnv/*", "*/target/*" })
  if vim.fn.executable("rg") == 1 then
    opt.grepprg = "rg --vimgrep --smart-case"
    opt.grepformat = "%f:%l:%c:%m"
  else
    opt.grepprg = "grep -rHnIE"
    opt.grepformat = "%f:%l:%m"
  end

  -- Lines, numbers, and visual guides.
  opt.number = true
  opt.relativenumber = true
  opt.cursorline = true
  opt.cursorlineopt = "line"
  opt.signcolumn = "yes"
  opt.wrap = false
  opt.linebreak = true
  opt.breakindent = true
  opt.list = true
  opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
  opt.smoothscroll = true
  opt.scrolloff = 8
  opt.sidescrolloff = 8

  -- Indentation.
  opt.tabstop = 2
  opt.shiftwidth = 2
  opt.expandtab = true
  opt.smartindent = true
  opt.autoindent = true

  -- Splits and windows.
  opt.splitbelow = true
  opt.splitright = true
  opt.winborder = "rounded"

  -- Editing and persistence.
  opt.clipboard = "unnamedplus"
  opt.mouse = "a"
  opt.undofile = true
  opt.undodir = vim.fn.stdpath("state") .. "/undo"
  opt.swapfile = false
  opt.backup = false
  opt.writebackup = false
  opt.showmode = false
  opt.inccommand = "split"
  opt.virtualedit = "block"
  opt.termguicolors = true

  -- Folds via treesitter (started open).
  opt.foldmethod = "expr"
  opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  opt.foldlevel = 99
  opt.foldlevelstart = 99
  opt.foldtext = ""

  -- Sessions.
  opt.sessionoptions = "buffers,curdir,folds,tabpages,winsize"

  -- Timing (no nvf `tm = 500` clobber).
  opt.updatetime = 250
  opt.timeoutlen = 300

  -- Spelling (unified across core, autocmds, and prose ftplugins).
  opt.spelllang = { "en", "id" }
  vim.fn.mkdir(vim.fn.stdpath("data") .. "/spell", "p")
  opt.spellfile = vim.fn.stdpath("data") .. "/spell/en.utf-8.add"

  if cfg.full then
    opt.formatexpr = "v:lua.require'conform'.formatexpr()"
  end

  -- Diagnostics: current-line virtual lines, rounded floats, crisp signs.
  local nerd = cfg.nerd_font
  vim.diagnostic.config({
    virtual_text = false,
    virtual_lines = { current_line = true },
    severity_sort = true,
    update_in_insert = false,
    float = { border = "rounded" },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = nerd and "󰅚 " or "E ",
        [vim.diagnostic.severity.WARN] = nerd and "󰀪 " or "W ",
        [vim.diagnostic.severity.INFO] = nerd and "󰋽 " or "I ",
        [vim.diagnostic.severity.HINT] = nerd and "󰌵 " or "H ",
      },
    },
  })

  -- Wana colorscheme (Dune Dark & Sietch Light) with non-blocking desktop mode follower.
  require("nvim_fn.core.background").setup()
  vim.cmd.colorscheme("wana")
end

return M
