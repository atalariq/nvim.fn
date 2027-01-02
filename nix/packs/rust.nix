# Rust pack: rust-analyzer (via PATH) + crates.nvim + rust grammar.
{
  pkgs,
  full ? true,
}:
let
  vp = pkgs.vimPlugins;
  gp = vp.nvim-treesitter.grammarPlugins;
in
{
  start = [ ];
  optAttrs = pkgs.lib.optionalAttrs full {
    "crates.nvim" = vp.crates-nvim;
  };
  grammars = with gp; [
    rust
  ];
}
