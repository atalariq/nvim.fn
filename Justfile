# Public editor profile.

system := `nix eval --raw --impure --expr builtins.currentSystem`

default:
    @just --list

fmt:
    stylua config/nvim

test:
    bash tests/test_link.sh

# Same proof as CI: evaluate, run the portable and editor smoke checks, start.
check: test
    nix flake check --no-build --no-update-lock-file --no-write-lock-file
    nix fmt -- --check flake.nix modules
    nix build --no-link .#checks.{{system}}.portable
    nix build --no-link .#checks.{{system}}.editor-smoke
    @just start

# Start the packaged editor in a throwaway home.
start:
    ./tests/start-smoke.sh nix run .#neovim --
