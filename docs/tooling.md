# Tooling

The package ships Neovim, the UI plugins and treesitter grammars. It ships no
language servers, formatters or linters. Those come from the project, so each
repository pins the versions it needs and the editor closure stays at 503 MiB.

## How a server starts

`config/nvim-fn/after/plugin/90-lsp-local.lua` holds one table of server names
and their binaries:

| nvim-lspconfig name | Binary |
|---|---|
| `basedpyright` | `basedpyright-langserver` |
| `bashls` | `bash-language-server` |
| `clangd` | `clangd` |
| `emmet_ls` | `emmet-ls` |
| `gopls` | `gopls` |
| `jsonls` | `vscode-json-language-server` |
| `lua_ls` | `lua-language-server` |
| `marksman` | `marksman` |
| `nixd` | `nixd` |
| `phpactor` | `phpactor` |
| `pyright` | `pyright-langserver` |
| `rust_analyzer` | `rust-analyzer` |
| `sqls` | `sqls` |
| `tailwindcss` | `tailwindcss-language-server` |
| `texlab` | `texlab` |
| `tinymist` | `tinymist` |
| `tombi` | `tombi` |
| `ts_ls` | `typescript-language-server` |
| `vtsls` | `vtsls` |
| `yamlls` | `yaml-language-server` |
| `zls` | `zls` |

A server is enabled only when its binary is on `PATH`. `vtsls` wins over
`ts_ls` and `basedpyright` wins over `pyright`; other servers attach by
filetype. The definitions themselves come from `nvim-lspconfig`.

To add a server, add a row to that table and make sure `nvim-lspconfig` knows
the name. To override one, put a file in `~/.config/nvf/lsp/<name>.lua`; Neovim
merges it over the default.

## Formatters and linters

`conform.nvim` and `nvim-lint` run whatever is on `PATH`:

```nix
formatters_by_ft = {
  lua = [ "stylua" ];
  nix = [ "nixfmt" ];
  python = [ "ruff_format" ];
  rust = [ "rustfmt" ];
  typescript = [ "prettier" ];
  typst = [ "typstyle" ];
  # ...
};
```

`nvim-lint` checks the binary before it runs a linter, so a project without
`ruff` or `eslint` does not fail on save. `conform` skips a formatter it cannot
find and reports it once.

## Per-project examples

Nix devshell:

```nix
devShells.default = pkgs.mkShell {
  packages = with pkgs; [
    vtsls
    ruff
    nixd
    lua-language-server
    nixfmt
    stylua
  ];
};
```

mise:

```toml
[tools]
ruff = "latest"
stylua = "latest"
shellcheck = "latest"
"npm:@vtsls/language-server" = "latest"
```

Anything that puts the binary on `PATH` works: a devshell, mise, asdf, a
container, or the host itself.

## Clipboard

The package does not bundle a clipboard provider. On Wayland, put
`wl-clipboard` on the host; on macOS, `pbcopy` is already there. Without one,
`unnamedplus` falls back to Neovim's internal register.
