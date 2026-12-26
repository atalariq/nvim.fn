# Shared option schema and package builder for nvim.fn modules.
{
  self,
}:
{
  mkOptions =
    {
      lib,
    }:
    {
      enable = lib.mkEnableOption "the nvim.fn Neovim editor package";
      user = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Account that owns the Hjem package and session variables.";
      };
      nerdFont = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Nerd Font icons in the packaged editor.";
      };
      setDefaultEditor = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Export EDITOR and VISUAL as nvim.";
      };
      runtime = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional runtime directory override passed to mkEditor.";
      };
    };

  mkPackage =
    {
      lib,
      pkgs,
      cfg,
    }:
    let
      system = pkgs.stdenv.hostPlatform.system;
    in
    if cfg.nerdFont && cfg.runtime == null then
      self.packages.${system}.neovim
    else
      self.lib.${system}.mkEditor (
        {
          inherit (cfg) nerdFont;
        }
        // lib.optionalAttrs (cfg.runtime != null) {
          inherit (cfg) runtime;
        }
      );
}
