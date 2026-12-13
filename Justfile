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
    #!/usr/bin/env bash
    set -euo pipefail
    home="$(mktemp -d)"
    trap 'rm -rf "$home"' EXIT
    HOME="$home" XDG_CONFIG_HOME="$home/.config" NVIM_FN_USER="$home/.config/nvf" \
      nix run .#neovim -- --headless -c qall!

# Link the minimal portable profile into $HOME without Nix.
link:
    ./scripts/link.sh

unlink:
    ./scripts/link.sh --undo

# Build the nvf editor used on Nix hosts, without activating anything.
build:
    nix build .#neovim --no-link

# List the plugins the editor carries.
plugins:
    #!/usr/bin/env bash
    set -euo pipefail
    pkg=$(nix build .#neovim --no-link --print-out-paths)
    cfg=$(sed -n "s/.*packpath:prepend('\([^']*\)'.*/\1/p" "$pkg/bin/nvim")
    ls "$cfg"/pack/mnw/start "$cfg"/pack/mnw/opt
