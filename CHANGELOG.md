# Changelog

## Unreleased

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
