# Neovim plugins that are not packaged in nixpkgs or nvf. Everything here is
# pinned with fetchFromGitHub so flake.nix stays limited to large dependencies.
#
# Exposes the extra packages and the nvf module that loads them.
{
  pkgs,
  profile ? "full",
}:
let
  inherit (pkgs) lib;
  isFull = profile == "full";
  kitehost = pkgs.vimUtils.buildVimPlugin {
    pname = "kitehost.nvim";
    version = "0-unstable-2026-10-01";
    src = pkgs.fetchFromGitHub {
      owner = "selimacerbas";
      repo = "kitehost.nvim";
      rev = "4cb5c94a84cc653e0b32e0c9aed95465a36fc94d";
      hash = "sha256-XHbCbooxN+29qCQT9XasihZFdYonDaWufFUSNowNdnk=";
    };
  };

  # mdkite 2.x requires kitehost >= 2.0.
  mdkite = pkgs.vimUtils.buildVimPlugin {
    pname = "mdkite.nvim";
    version = "0-unstable-2026-10-02";
    src = pkgs.fetchFromGitHub {
      owner = "selimacerbas";
      repo = "mdkite.nvim";
      rev = "dded03dc6cce87364b48260b2ffbace575a6add7";
      hash = "sha256-V3NRsP7ZGR+6p5wC/lS1nebnPsLevLgT4HWcDO1TKyo=";
    };
    dependencies = [ kitehost ];
  };

in
{
  packages = {
    inherit
      kitehost
      mdkite
      ;
  };

  module = {
    vim = {
      # The HTTP server must be on the packpath before mdkite loads, and lz.n
      # carries no dependency list, so it stays a start plugin while mdkite
      # loads on its own command. Minimal does not carry mdkite at all.
      startPlugins = lib.optionals isFull [ kitehost ];
      lazy.plugins = lib.optionalAttrs isFull {
        "mdkite.nvim" = {
          package = mdkite;
          cmd = [ "MdKite" ];
          setupModule = "mdkite";
          setupOpts = {
            instance_mode = "takeover";
            port = 0;
            open_browser = true;
            default_theme = "dark";
            debounce_ms = 300;
          };
        };
      };
    };
  };
}
