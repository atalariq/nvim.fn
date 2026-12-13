# Language packs

`neovim-full` enables the languages below plus the base set in
`modules/nvf.nix`. The closure is 2.0 GiB; the minimal package is 486 MiB.

Measure the current numbers:

```sh
pkg=$(nix build .#neovim-full --no-link --print-out-paths)
nix path-info -S -r "$pkg" | sort -rn -k2 | head -30
```

`nix path-info -S` prints each path's whole dependency closure, so the numbers
below overlap and cannot be added up.

## Enabled

| Language | LSP | Formatter |
|---|---|---|
| TypeScript, TSX | `vtsls` (declared directly, without the Vue plugin) | none |
| Python | `basedpyright` | `ruff` |
| Rust | `rust-analyzer` | none |
| Nix | `nixd` | `nixfmt` |
| Lua | `lua-language-server`, `lazydev` | none |
| HTML, CSS | `emmet-ls`, `tailwindcss-language-server` | none |
| Markdown | none | `rumdl` |
| Typst | `tinymist` | none |
| TeX | `texlab` | none |
| Bash | `bash-language-server` | none |
| JSON, YAML, TOML | `jsonls`, `yamlls`, `tombi` | `tombi` |

## Biggest packages

| Package | Closure | Serves |
|---|---:|---|
| `git` | 386 MiB | Every profile |
| `vtsls` | 368 MiB | TypeScript, TSX |
| `tinymist` | 293 MiB | Typst |
| `emmet-ls` | 269 MiB | HTML, CSS abbreviations |
| `basedpyright` | 229 MiB | Python |
| `tailwindcss-language-server` | 218 MiB | Tailwind classes |
| `yaml-language-server` | 216 MiB | YAML |
| `yamllint` | 215 MiB | YAML linting |
| `lua-language-server` | ~150 MiB | Lua |
| `rust-analyzer` | ~100 MiB | Rust |

## What was removed

`clang`, `go`, `fish`, `php`, `vue`, `sql` and Python's extra diagnostics
(`mypy`, `diff-cover`) are gone. That took the full closure from 5.0 GiB to
2.0 GiB. C and C++ went because competitive programming is retired.

The `vtsls` preset registers the Vue TypeScript plugin, which pulls
`vue-language-server` even when the Vue language module is off. `langs.nix`
declares the server directly instead, so Vue costs nothing.

## Further cuts

| Remove | Saves | Cost |
|---|---:|---|
| `lsp.presets.emmet-ls` | 269 MiB | No HTML/CSS abbreviation expansion |
| `lsp.presets.tailwindcss-language-server` | 218 MiB | No Tailwind class completion |
| `yamllint` from `extraPackages` and `nvim-lint` | 215 MiB | YAML linting goes, the YAML LSP stays |
| `languages.typst` and `tinymist` | 293 MiB | No Typst editing |

The minimal package has no language toolchain at all. It is 486 MiB and is the
right choice when the host already provides the servers.

## Adding a language back

Set `vim.languages.<name>.enable = true` in `modules/langs.nix`, or in
`modules/nvf.nix` for the shared base set, then rebuild. The language module
brings its LSP, formatter and linter together, so the closure cost returns with
it.
