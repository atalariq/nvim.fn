# nix-darwin module for nvim.fn: Hjem package plus system EDITOR/VISUAL defaults.
{
  self,
}:
{
  config,
  lib,
  ...
}:
let
  cfg = config.programs.nvim-fn;
in
{
  imports = [ (import ./hjem.nix { inherit self; }) ];

  config = lib.mkIf (cfg.enable && cfg.setDefaultEditor) {
    environment.variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}
