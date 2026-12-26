# Platform-neutral Hjem module for nvim.fn.
{
  self,
}:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  common = import ./module-common.nix { inherit self; };
  cfg = config.programs.nvim-fn;
  editorPkg = common.mkPackage { inherit lib pkgs cfg; };
in
{
  options.programs.nvim-fn = common.mkOptions { inherit lib; };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.user != "";
        message = "programs.nvim-fn.user must be set when programs.nvim-fn.enable is true";
      }
    ];

    hjem.users.${cfg.user} = {
      packages = [ editorPkg ];
      environment.sessionVariables = lib.mkIf cfg.setDefaultEditor {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };
    };
  };
}
