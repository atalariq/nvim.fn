# Public editor profile.

default:
    @just --list

fmt:
    stylua config/nvim

[positional-arguments]
link *args:
    ./scripts/link.sh "$@"

unlink:
    ./scripts/link.sh --undo

build:
    nix build .#neovim

build-minimal:
    nix build .#minimal

plugins:
    @nix run .#neovim -- --headless -i NONE -u NONE \
        --cmd 'lua local pkg = vim.opt.packpath:get()[1]; \
        for _, path in ipairs(vim.fn.globpath(pkg, "pack/*/{start,opt}/*", false, true)) do \
          io.write(vim.fn.fnamemodify(path, ":t"), "\n") end' +qa

test:
    bash tests/test_link.sh

# Same proof as CI: evaluate, format-check, run portable/full/minimal smoke checks, and start.
check system=`nix eval --raw --impure --expr builtins.currentSystem`: test
    nix flake check --no-build --no-update-lock-file --no-write-lock-file
    nix fmt -- --check flake.nix nix/*.nix nix/*/*.nix
    nix build --no-link .#checks.{{system}}.portable
    nix build --no-link .#checks.{{system}}.editor-smoke
    nix build --no-link .#checks.{{system}}.minimal-smoke
    @just start

# Start the packaged editor in a throwaway home.
start:
    ./tests/start-smoke.sh nix run .#neovim --
