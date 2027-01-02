# Shared option schema and package builder for nvim.fn Nix modules.
{
  self,
}:
{
  mkOptions =
    {
      lib,
    }:
    let
      inherit (lib) types;
    in
    {
      enable = lib.mkEnableOption "the nvim.fn Neovim editor package";
      user = lib.mkOption {
        type = types.str;
        default = "";
        description = "Account that owns the Hjem package and session variables.";
      };
      preset = lib.mkOption {
        type = types.enum [
          "full"
          "minimal"
        ];
        default = "full";
        description = "Package preset: full (all language packs + plugins) or minimal (core + treesitter).";
      };
      packs = lib.mkOption {
        type = types.attrsOf types.bool;
        default = { };
        description = "Optional per-pack overrides (base, web, rust, cpp, go, prose).";
      };
      integrations = lib.mkOption {
        type = types.attrsOf types.bool;
        default = { };
        description = "Optional external integration overrides (rex, wakatime, git_tui).";
      };
      nerdFont = lib.mkOption {
        type = types.bool;
        default = true;
        description = "Enable Nerd Font icons in the packaged editor.";
      };
      setDefaultEditor = lib.mkOption {
        type = types.bool;
        default = true;
        description = "Export EDITOR and VISUAL as nvim.";
      };
      runtime = lib.mkOption {
        type = types.nullOr types.path;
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
      isDefaultFull =
        cfg.preset == "full"
        && cfg.packs == { }
        && cfg.integrations == { }
        && cfg.nerdFont
        && cfg.runtime == null;
      isDefaultMinimal =
        cfg.preset == "minimal"
        && cfg.packs == { }
        && cfg.integrations == { }
        && cfg.nerdFont
        && cfg.runtime == null;
    in
    if isDefaultFull then
      self.packages.${system}.neovim
    else if isDefaultMinimal then
      self.packages.${system}.minimal
    else
      self.lib.${system}.mkEditor (
        {
          inherit (cfg)
            preset
            packs
            integrations
            nerdFont
            ;
        }
        // lib.optionalAttrs (cfg.runtime != null) {
          inherit (cfg) runtime;
        }
      );
}
