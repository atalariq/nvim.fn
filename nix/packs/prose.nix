# Prose pack: longform Markdown & Typst writing with on-demand rendering and live preview.
{
  pkgs,
  full ? true,
}:
let
  vp = pkgs.vimPlugins;
  gp = vp.nvim-treesitter.grammarPlugins;
  # Strip nixpkgs's hardcoded tinymist (320 MiB) and websocat store paths;
  # plugins/init.lua resolves both from the project/host PATH instead.
  typstPreview = vp.typst-preview-nvim.overrideAttrs {
    postPatch = "";
  };
in
{
  start = [ ];
  optAttrs = pkgs.lib.optionalAttrs full {
    "render-markdown.nvim" = vp.render-markdown-nvim;
    "typst-preview.nvim" = typstPreview;
    "img-clip.nvim" = vp.img-clip-nvim;
  };
  grammars = with gp; [
    typst
  ];
}
