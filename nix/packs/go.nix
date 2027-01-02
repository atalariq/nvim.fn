# Go pack: gopls/gofumpt/golangci-lint (via PATH) + Go grammars.
{
  pkgs,
  full ? true,
}:
let
  gp = pkgs.vimPlugins.nvim-treesitter.grammarPlugins;
in
{
  start = [ ];
  optAttrs = { };
  grammars = with gp; [
    go
    gomod
    gosum
  ];
}
