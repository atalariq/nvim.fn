# Changelog

## Unreleased

- `wana` follows the terminal's light or dark mode, or the desktop portal when
  the terminal stays silent, and lets the terminal's background through.
  `'background'` is no longer pinned to dark.
- The packaged fzf-lua picker takes all its colours from the colorscheme.
- Portable and packaged profiles share the `wana` colorscheme, ftplugins,
  treesitter queries, autocommands, `:Bdelete` and `:YankRef` from
  `config/nvim/`.
- Add `marksman` and `tinymist` LSP support, typst formatting with
  `typstyle`, and more treesitter grammars.
- Portable `<leader>ff` and `<leader>fg` treat input as literal text.
- Nerd Font icons are on by default in the package.
- Build the editor from `nixpkgs-unstable`, bringing Neovim 0.13.
- One Nix package (`.#neovim`); the minimal/full split is gone.
- Language tooling (LSP, formatter, linter) comes from the project `PATH`.
  The package ships none, and the closure is about 500 MiB.
- Personal changes load from `~/.config/nvf/user.lua` with `:UserConfig`,
  without a rebuild.
- Review loop: `:YankRef` and `:YankRefText`, lazygit at the repository root,
  trouble, nvim-treesitter-context and inc-rename.
- Portable installer: one destination, honors `XDG_CONFIG_HOME`, backs up an
  existing config, refuses a foreign symlink, and `--undo` removes only its
  own link.
- CI builds the package on `x86_64-linux` and `aarch64-linux`, and runs the
  portable and editor smoke checks.
