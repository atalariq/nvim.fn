# Core Neovim state: globals, options, diagnostics and the editor-wide
# autocommands. Editor-wide autocommands are shared from
# config/nvim/lua/autocmds.lua so the portable and packaged profiles stay in
# lockstep from a single source.
{ nerdFont }:
{ lib, ... }:
let
  inherit (lib.generators) mkLuaInline;
  diagnosticSigns =
    if nerdFont then
      ''
        {
          [vim.diagnostic.severity.ERROR] = "󰅚 ",
          [vim.diagnostic.severity.WARN] = "󰀪 ",
          [vim.diagnostic.severity.INFO] = "󰋽 ",
          [vim.diagnostic.severity.HINT] = "󰌵 ",
        }
      ''
    else
      ''
        {
          [vim.diagnostic.severity.ERROR] = "E ",
          [vim.diagnostic.severity.WARN] = "W ",
          [vim.diagnostic.severity.INFO] = "I ",
          [vim.diagnostic.severity.HINT] = "H ",
        }
      '';
in
{
  vim = {
    globals = {
      mapleader = " ";
      maplocalleader = "\\";
      have_nerd_font = nerdFont;
    };

    # nvf owns the option surface; these are the values that are not covered
    # by nvf's own defaults.
    preventJunkFiles = true;
    hideSearchHighlight = true;
    searchCase = "smart";
    lineNumberMode = "relNumber";
    undoFile.enable = true;

    options = {
      clipboard = "unnamedplus";
      mouse = "a";
      smoothscroll = true;
      updatetime = 250;
      timeoutlen = 300;
      signcolumn = "yes";
      cursorline = true;
      tabstop = 2;
      shiftwidth = 2;
      expandtab = true;
      smartindent = true;
      breakindent = true;
      linebreak = true;
      list = true;
      listchars = {
        tab = "» ";
        trail = "·";
        nbsp = "␣";
      };
      wrap = false;
      showmode = false;
      scrolloff = 8;
      sidescrolloff = 8;
      foldlevel = 99;
      foldlevelstart = 99;
      sessionoptions = "buffers,curdir,folds,tabpages,winsize";
      pumheight = 10;
      completeopt = "menu,menuone,noselect";
      splitbelow = true;
      splitright = true;
      virtualedit = "block";
      winborder = "rounded";
      spelllang = "en_us,id";
      # Conform is always present now; the formatexpr uses it.
      formatexpr = "v:lua.require'conform'.formatexpr()";
    };

    diagnostics = {
      enable = true;
      config = {
        signs = {
          text = mkLuaInline diagnosticSigns;
        };
        virtual_text = false;
        virtual_lines = {
          current_line = true;
        };
        severity_sort = true;
        update_in_insert = false;
        float = {
          border = "rounded";
        };
      };
    };

    luaConfigRC = {
      dotfilesAutocmds = ''
        do
          ${builtins.readFile ../config/nvim/lua/autocmds.lua}
        end
      '';
      dotfilesSpell = ''
        vim.fn.mkdir(vim.fn.stdpath("data") .. "/spell", "p")
        vim.o.spellfile = vim.fn.stdpath("data") .. "/spell/en.utf-8.add"
      '';
    };

    # Same theme setup as config/nvim/lua/options.lua. 'background' stays
    # unset so Nvim keeps following the terminal.
    luaConfigPost = ''
      vim.g.wana_transparent = true
      do
        ${builtins.readFile ../config/nvim/lua/background.lua}
      end
      vim.cmd.colorscheme("wana")
    '';
  };
}
