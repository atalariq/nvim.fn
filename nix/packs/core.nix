# Core pack: base plugins, spell dictionaries, and essential grammars.
{
  pkgs,
  full ? true,
}:
let
  vp = pkgs.vimPlugins;
  gp = vp.nvim-treesitter.grammarPlugins;

  spellPlugin = pkgs.vimUtils.buildVimPlugin {
    pname = "dotfiles-spell";
    version = "2026-10-31";
    src = pkgs.linkFarm "dotfiles-spell" [
      {
        name = "spell/en.utf-8.spl";
        path = pkgs.fetchurl {
          url = "https://ftp.nluug.nl/pub/vim/runtime/spell/en.utf-8.spl";
          sha256 = "0w1h9lw2c52is553r8yh5qzyc9dbbraa57w9q0r9v8xn974vvjpy";
        };
      }
      {
        name = "spell/id.utf-8.spl";
        path = pkgs.fetchurl {
          url = "https://ftp.nluug.nl/pub/vim/runtime/spell/id.utf-8.spl";
          sha256 = "0jzb0lj2zvijh340j0vnxxnicrqq48fmxg9ra8qnynd08wn4kmki";
        };
      }
    ];
  };
in
{
  # Only search binaries needed by fzf-lua & grug-far; git/lazygit/diffbandit
  # come from the host PATH (avoiding ~105 MiB for gitMinimal + gettext/krb5).
  extraBinPath = with pkgs; [
    ripgrep
    fd
    fzf
  ];

  start = [
    vp.nvim-treesitter
    spellPlugin
  ]
  ++ pkgs.lib.optionals full [
    vp.lz-n
    vp.lzn-auto-require
    vp.plenary-nvim
    vp.nvim-lspconfig
    vp.friendly-snippets
    vp.oil-nvim
    vp.mini-ai
    vp.mini-align
    vp.mini-bracketed
    vp.mini-icons
    vp.mini-move
    vp.mini-splitjoin
    vp.mini-statusline
    vp.mini-surround
    vp.mini-tabline
  ];

  # Keys match lz.n spec names and vim.pack directory names verbatim.
  optAttrs = pkgs.lib.optionalAttrs full {
    "blink.cmp" = vp.blink-cmp;
    "conform.nvim" = vp.conform-nvim;
    "dial.nvim" = vp.dial-nvim;
    "dropbar.nvim" = vp.dropbar-nvim;
    "fidget.nvim" = vp.fidget-nvim;
    "flash.nvim" = vp.flash-nvim;
    "fzf-lua" = vp.fzf-lua;
    "gitsigns.nvim" = vp.gitsigns-nvim;
    "grug-far.nvim" = vp.grug-far-nvim;
    "harpoon2" = vp.harpoon2;
    "inc-rename.nvim" = vp.inc-rename-nvim;
    "lazydev.nvim" = vp.lazydev-nvim;
    "nvim-autopairs" = vp.nvim-autopairs;
    "nvim-lint" = vp.nvim-lint;
    "nvim-treesitter-context" = vp.nvim-treesitter-context;
    "quicker.nvim" = vp.quicker-nvim;
    "trouble.nvim" = vp.trouble-nvim;
    "which-key.nvim" = vp.which-key-nvim;
  };

  grammars = [
    pkgs.tree-sitter-grammars.tree-sitter-kdl
  ]
  ++ (with gp; [
    bash
    diff
    fish
    git_rebase
    gitcommit
    json
    lua
    markdown
    markdown_inline
    nix
    python
    query
    regex
    sql
    toml
    vim
    yaml
  ]);
}
