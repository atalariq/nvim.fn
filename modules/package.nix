{
  nvf,
  pkgs,
  # The store copy of the runtime tree is the default. A private host can pass
  # a live path so after/ftplugin, queries and snippets stay editable.
  runtime ? ../config/nvim-fn,
  nerdFont ? false,
}:
(nvf.lib.neovimConfiguration {
  inherit pkgs;
  modules = [
    (import ./nvf.nix { inherit runtime nerdFont; })
    (import ./runtime-layer.nix { inherit runtime; })
  ];
}).neovim
