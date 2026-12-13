{ pkgs, ... }:
{
  vim = {
    # The vtsls preset also registers the Vue TypeScript plugin, which pulls
    # vue-language-server. Vue is not part of this configuration, so the
    # server is declared directly without it.
    lsp.servers.vtsls = {
      enable = true;
      cmd = [
        "${pkgs.vtsls}/bin/vtsls"
        "--stdio"
      ];
      root_markers = [
        ".git"
        "tsconfig.json"
        "package.json"
      ];
      capabilities.semanticTokensProvider = false;
    };

    languages = {
      typescript = {
        enable = true;
        lsp.servers = [ ];
      };
      tsx = {
        enable = true;
        lsp.servers = [ ];
      };
      python = {
        enable = true;
        format.type = [ "ruff" ];
        # mypy and diff-cover were the extra diagnostics; basedpyright and
        # ruff already report what a review needs.
        extraDiagnostics.enable = false;
      };
      rust.enable = true;
    };
  };
}
