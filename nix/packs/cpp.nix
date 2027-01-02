# C / C++ pack: clangd & neocmake (via PATH) + C/C++/build-system grammars.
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
    c
    cmake
    cpp
    make
    meson
  ];
}
