{
  description = "Modular mnw-based Neovim distribution with unified Lua packs";

  nixConfig = {
    extra-substituters = [
      "https://cache.nixos.org"
      # CI builds the editor closures here, so a fresh host substitutes instead of rebuilding.
      "https://atalariq.cachix.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      # Public key of https://cachix.org/api/v1/cache/atalariq.
      "atalariq.cachix.org-1:z3iXkfCPQAAy/qNwGVF7YEtQ2leRb3wyCLJ4HT6qJGE="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mnw.url = "github:Gerg-L/mnw";
  };

  outputs =
    {
      self,
      nixpkgs,
      mnw,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      mkEditor =
        system: args:
        import ./nix/package.nix (
          {
            inherit mnw;
            pkgs = pkgsFor system;
          }
          // args
        );
    in
    {
      packages = forAllSystems (system: {
        default = mkEditor system { preset = "full"; };
        neovim = mkEditor system { preset = "full"; };
        minimal = mkEditor system { preset = "minimal"; };
      });

      # Consumers can build custom pack/glyph variants without forking the flake.
      lib = forAllSystems (system: {
        mkEditor = args: mkEditor system args;
      });

      hjemModules = {
        default = import ./nix/modules/hjem.nix { inherit self; };
        nvim-fn = self.hjemModules.default;
      };

      nixosModules = {
        default = import ./nix/modules/nixos.nix { inherit self; };
        nvim-fn = self.nixosModules.default;
      };

      darwinModules = {
        default = import ./nix/modules/darwin.nix { inherit self; };
        nvim-fn = self.darwinModules.default;
      };

      formatter = forAllSystems (system: (pkgsFor system).nixfmt);

      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              just
              nixd
              nixfmt
            ];
          };
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          lock = builtins.fromJSON (builtins.readFile ./config/nvim/nvim-pack-lock.json);
          plugin = lock.plugins.nvim-treesitter;
          treesitter = pkgs.fetchgit {
            url = plugin.src;
            inherit (plugin) rev;
            sparseCheckout = [
              "/LICENSE"
              "/lockfile.json"
              "/lua/"
              "/plugin/"
              "/queries/fish/"
            ];
            nonConeMode = true;
            hash = "sha256-fgDbaC4fAb+GVH5250wPNykrAq0dP/QHJOwADlo3zMU=";
          };
          parsers = with pkgs.vimPlugins.nvim-treesitter.grammarPlugins; [
            bash
            c
            cpp
            css
            fish
            go
            html
            javascript
            json
            lua
            markdown
            markdown_inline
            nix
            python
            rust
            toml
            tsx
            typescript
            typst
            yaml
          ];
          mkSmokeCheck =
            name: editorPkg: mode:
            pkgs.runCommand name
              {
                nativeBuildInputs = [
                  pkgs.git
                  editorPkg
                ];
              }
              ''
                export HOME=$TMPDIR/home
                export XDG_CONFIG_HOME=$HOME/.config
                export XDG_DATA_HOME=$HOME/.local/share
                export XDG_STATE_HOME=$HOME/.local/state
                mkdir -p "$HOME"
                NVIM_FN_SMOKE_MODE="${mode}" nvim --headless \
                  -c 'luafile ${./tests/editor-smoke.lua}' -c 'cquit 1' 2>error.log || {
                    cat error.log >&2
                    exit 1
                  }
                if grep -qE 'Error detected|E[0-9]+:' error.log; then
                  cat error.log >&2
                  exit 1
                fi
                touch $out
              '';
        in
        {
          editor = self.packages.${system}.neovim;
          minimal = self.packages.${system}.minimal;

          # Exercise both portable startup paths without cloning or installing at runtime.
          portable =
            pkgs.runCommand "nvim-portable-check"
              {
                nativeBuildInputs = [
                  pkgs.git
                  pkgs.neovim
                ];
              }
              ''
                export HOME=$TMPDIR/home
                export XDG_CONFIG_HOME=$HOME/.config
                export XDG_DATA_HOME=$HOME/.local/share
                export XDG_STATE_HOME=$HOME/.local/state
                mkdir -p "$HOME"
                export NVIM_NO_PACK=1
                smoke() {
                  NVIM_FN_PORTABLE="$1" timeout -k 5s 60s nvim --headless \
                    --cmd 'let g:loaded_spellfile_plugin=1' \
                    -u ${./config/nvim}/init.lua \
                    --cmd "set runtimepath^=${./config/nvim}" \
                    --cmd "set runtimepath+=${./config/nvim}/after" \
                    "''${@:2}" \
                    -c 'luafile ${./tests/editor-smoke.lua}' -c 'cquit 1' 2>error.log || {
                      echo "Portable smoke ($1) failed with status $?" >&2
                      cat error.log >&2
                      exit 1
                    }
                  if grep -qE 'Error detected|E[0-9]+:' error.log; then
                    cat error.log >&2
                    exit 1
                  fi
                }

                smoke minimal
                cp -R ${treesitter} "$TMPDIR/nvim-treesitter"
                chmod -R u+w "$TMPDIR/nvim-treesitter"
                mkdir -p "$TMPDIR/nvim-treesitter/parser"
                for grammar in ${pkgs.lib.escapeShellArgs parsers}; do
                  ln -s "$grammar"/parser/*.so "$TMPDIR/nvim-treesitter/parser/"
                done
                smoke treesitter --cmd "set runtimepath^=$TMPDIR/nvim-treesitter"
                touch $out
              '';

          editor-smoke = mkSmokeCheck "nvim-editor-smoke" self.packages.${system}.neovim "full";
          minimal-smoke = mkSmokeCheck "nvim-minimal-smoke" self.packages.${system}.minimal "minimal";

          link = pkgs.runCommand "link-tests" { nativeBuildInputs = [ pkgs.bash ]; } ''
            cd ${self}
            export HOME=$TMPDIR/home
            mkdir -p "$HOME"
            bash tests/test_link.sh
            touch $out
          '';
        }
      );
    };
}
