{
  description = "Shared nvf-based Neovim configuration";

  nixConfig = {
    extra-substituters = [
      "https://cache.nixos.org"
      # CI builds the editor closure here, so a fresh host does not rebuild it.
      "https://atalariq.cachix.org"
      "https://nix-community.cachix.org"
      "https://nvf.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      # Public key of https://cachix.org/api/v1/cache/atalariq.
      "atalariq.cachix.org-1:z3iXkfCPQAAy/qNwGVF7YEtQ2leRb3wyCLJ4HT6qJGE="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      # nvf publishes the framework closure; the plugins in this repo still build.
      "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nvf,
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
        import ./modules/package.nix (
          {
            inherit nvf;
            pkgs = pkgsFor system;
          }
          // args
        );
    in
    {
      packages = forAllSystems (system: {
        default = mkEditor system { nerdFont = true; };
        neovim = mkEditor system { nerdFont = true; };
      });

      # Consumers that want a different glyph setting can build their own
      # variant without forking the flake.
      lib = forAllSystems (system: {
        mkEditor = args: mkEditor system args;
      });

      hjemModules = {
        default = import ./modules/hjem.nix { inherit self; };
        nvim-fn = self.hjemModules.default;
      };

      nixosModules = {
        default = import ./modules/nixos.nix { inherit self; };
        nvim-fn = self.nixosModules.default;
      };

      darwinModules = {
        default = import ./modules/darwin.nix { inherit self; };
        nvim-fn = self.darwinModules.default;
      };

      formatter = forAllSystems (system: (pkgsFor system).nixfmt);

      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShell {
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
          # Fetch the locked runtime and Fish queries as a fixed build input.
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
          # pack.lua asks the installer for these parsers during setup.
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
            typescript
            typst
            yaml
          ];
        in
        {
          # nvf builds the editor used on Nix hosts.
          editor = self.packages.${system}.neovim;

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
                  # Markdown buffers otherwise prompt to download the missing Indonesian dictionary.
                  NVIM_FN_PORTABLE="$1" timeout -k 5s 60s nvim --headless \
                    --cmd 'let g:loaded_spellfile_plugin=1' \
                    -u ${./config/nvim}/init.lua \
                    --cmd "set runtimepath^=${./config/nvim}" \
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
                # The locked plugin checks for a writable parser directory beside its Lua files.
                cp -R ${treesitter} "$TMPDIR/nvim-treesitter"
                chmod -R u+w "$TMPDIR/nvim-treesitter"
                mkdir -p "$TMPDIR/nvim-treesitter/parser"
                for grammar in ${pkgs.lib.escapeShellArgs parsers}; do
                  ln -s "$grammar"/parser/*.so "$TMPDIR/nvim-treesitter/parser/"
                done
                smoke treesitter --cmd "set runtimepath^=$TMPDIR/nvim-treesitter"
                touch $out
              '';

          # The packaged editor must start, and the review commands must work.
          editor-smoke =
            pkgs.runCommand "nvim-editor-smoke"
              {
                nativeBuildInputs = [
                  pkgs.git
                  self.packages.${system}.neovim
                ];
              }
              ''
                export HOME=$TMPDIR/home
                export XDG_CONFIG_HOME=$HOME/.config
                mkdir -p "$HOME"
                nvim --headless -c 'luafile ${./tests/editor-smoke.lua}' -c 'cquit 1' 2>error.log || {
                  cat error.log >&2
                  exit 1
                }
                if grep -qE 'Error detected|E[0-9]+:' error.log; then
                  cat error.log >&2
                  exit 1
                fi
                touch $out
              '';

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
