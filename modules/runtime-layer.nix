# Shared runtime data (colorscheme, base ftplugins, treesitter query injections)
# lives once under config/nvim/ and is layered beneath config/nvim-fn/ (or a
# caller's custom `runtime` override) so neither profile duplicates files.
{
  pkgs,
  runtime,
}:
let
  sharedRuntime = pkgs.runCommand "nvim-fn-shared-runtime" { } ''
    mkdir -p "$out/colors" "$out/after"
    ln -s ${../config/nvim/colors/wana.lua} "$out/colors/wana.lua"
    cp -rs ${../config/nvim/after}/. "$out/after/"
  '';
in
_: {
  vim.additionalRuntimePaths = [
    {
      path = runtime;
      position = "prepend";
    }
    {
      path = sharedRuntime;
      position = "prepend";
    }
    {
      path = "${sharedRuntime}/after";
      position = "append";
    }
    {
      path = "${runtime}/after";
      position = "append";
    }
  ];
}
