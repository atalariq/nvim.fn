# Language packs

`neovim-full` enables every language listed in `modules/langs.nix` and
`modules/nvf.nix`. The closure is 5.0 GiB; the minimal package is 486 MiB.

Measure the current numbers:

```sh
pkg=$(nix build .#neovim-full --no-link --print-out-paths)
nix path-info -S -r "$pkg" | sort -rn -k2 | head -30
```

`nix path-info -S` prints each path's whole dependency closure, so the numbers
below overlap and cannot be added up. They rank what to remove first.

## Biggest packages

| Package | Closure | Serves |
|---|---:|---|
| `clang-tools` | 2.0 GiB | C, C++ (`languages.clang`) |
| `gotools` | 532 MiB | Go imports and formatting |
| `fish-lsp` | 464 MiB | Fish scripting |
| `phpactor` | 408 MiB | PHP |
| `git` | 386 MiB | Every profile |
| `vtsls` | 368 MiB | TypeScript, TSX |
| `phpstan` | 320 MiB | PHP |
| `fish` | 311 MiB | Shell |
| `sqlfluff` | 294 MiB | SQL |
| `tinymist` | 293 MiB | Typst |
| `php` | 290 MiB | PHP |
| `mypy` | 287 MiB | Python |
| `php-cs-fixer` | 282 MiB | PHP |
| `go` | 269 MiB | Go |
| `emmet-ls` | 269 MiB | HTML, CSS |
| `diff-cover` | 264 MiB | Python |
| `vue-language-server` | 255 MiB | Vue |

## What to cut first

1. **`clang` ~2.0 GiB.** The single biggest lever. Removing
   `languages.clang.enable` drops C and C++ support and about 40% of the
   closure. Keep it only if C or C++ is edited regularly.
2. **PHP ~1.2 GiB.** `phpactor`, `phpstan`, `php-cs-fixer` and the PHP runtime
   arrive together with `languages.php.enable`.
3. **Fish ~0.7 GiB.** `fish-lsp` and the `fish` binary come from
   `languages.fish` plus the `fish` entry in `extraPackages`.
4. **Vue ~0.25 GiB, SQL ~0.3 GiB, TeX, Zsh.** Smaller, but each is a toolchain
   that does nothing until a file of that language is opened.

The core set — TypeScript, Python, Go, Rust, Nix, Lua, Markdown, JSON, YAML,
TOML, Bash, HTML and CSS — is roughly 1.5 GiB and covers the review workflow.

The minimal package has no language toolchain at all. It is 486 MiB and is the
right choice when the host already provides the servers.

## Platforms

All three systems evaluate (`nix flake check --all-systems --no-build`), and the
`platforms` CI job builds both packages on `aarch64-linux` and `aarch64-darwin`.
A smaller language set lowers the chance that one toolchain breaks either
platform.
