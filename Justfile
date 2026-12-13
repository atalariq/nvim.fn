# Public editor profile. Host deployment lives in the private inventory.

system := `nix eval --raw --impure --expr builtins.currentSystem`

default:
    @just --list

fmt:
    stylua config/nvim

test:
    bash tests/test_link.sh

# Same proof as CI: evaluate, run the portable check, start the editor.
check: test
    nix flake check --no-build --no-update-lock-file --no-write-lock-file
    nix build --no-link .#checks.{{system}}.portable
    nix run .#neovim -- --headless -c qall!

# Link the minimal portable profile into $HOME without Nix.
link:
    ./scripts/link.sh

unlink:
    ./scripts/link.sh --undo

# Build the nvf editor used on Nix hosts, without activating anything.
build:
    nix build .#neovim-full --no-link

# List the plugins the full editor carries.
plugins:
    #!/usr/bin/env bash
    set -euo pipefail
    pkg=$(nix build .#neovim-full --no-link --print-out-paths)
    cfg=$(sed -n "s/.*packpath:prepend('\([^']*\)'.*/\1/p" "$pkg/bin/nvim")
    ls "$cfg"/pack/mnw/start "$cfg"/pack/mnw/opt
