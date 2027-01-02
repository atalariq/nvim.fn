# Tooling & External Integrations

`nvim.fn` bundles only Neovim, plugins, treesitter grammars, and three tiny core
search CLIs (`ripgrep`, `fd`, `fzf`). `git`, every language server, formatter,
linter, and external TUI come from the project devshell or host `PATH`.

## Language Packs (`config/nvim/lua/nvim_fn/packs/`)

Each server is enabled lazily on the first opened file (`BufReadPre`/`BufNewFile`)
only when its binary is found on `PATH`.

### Web (`packs/web.lua`)

| Tool | Role | Binary on `PATH` | Notes |
| --- | --- | --- | --- |
| `vtsls` | LSP (TS/JS/JSX/TSX) | `vtsls` | Supersedes `ts_ls`; `autoUseWorkspaceTsdk = true` picks up workspace TypeScript & `@effect/language-service` |
| `astro` | LSP | `astro-ls` | Astro components |
| `svelte` | LSP | `svelteserver` | Svelte |
| `vue_ls` | LSP | `vue-language-server` | Vue |
| `html` / `cssls` | LSP | `vscode-html-language-server` / `vscode-css-language-server` | HTML & CSS/SCSS |
| `tailwindcss` | LSP | `tailwindcss-language-server` | Tailwind class completion & diagnostics |
| `emmet_ls` | LSP | `emmet-ls` | Emmet abbreviations |
| `jsonls` | LSP | `vscode-json-language-server` | JSON / JSONC |
| `biome` / `oxlint` / `eslint` | LSP / Lint / Format | `biome` / `oxlint` / `vscode-eslint-language-server` / `eslint_d` | `conform` picks `biome` if `biome.json(c)` exists, `oxfmt` if `.oxfmtrc.json` exists, else `prettierd`/`prettier` |

### Rust (`packs/rust.lua`)

| Tool | Role | Binary on `PATH` | Notes |
| --- | --- | --- | --- |
| `rust_analyzer` | LSP | `rust-analyzer` | `check.command = "clippy"`, excludes `.direnv`/`target`; auto-uses `lspmux` if socket exists in `$XDG_RUNTIME_DIR` |
| `rustfmt` | Formatter | `rustfmt` | Via `conform.nvim` |

### C / C++ (`packs/cpp.lua`)

| Tool | Role | Binary on `PATH` | Notes |
| --- | --- | --- | --- |
| `clangd` | LSP | `clangd` | `--background-index`, `--clang-tidy`, `--header-insertion=iwyu`, `<leader>ch` switches source/header |
| `neocmake` | LSP | `neocmakelsp` | CMake files |
| `clang_format` | Formatter | `clang-format` | Via `conform.nvim` |

### Go (`packs/go.lua`)

| Tool | Role | Binary on `PATH` | Notes |
| --- | --- | --- | --- |
| `gopls` | LSP | `gopls` | `gofumpt = true`, `staticcheck = true`, inlay hints |
| `goimports` / `gofumpt` | Formatter | `goimports`, `gofumpt` | Via `conform.nvim` |
| `golangcilint` | Linter | `golangci-lint` | Via `nvim-lint` |

### Base (`packs/base.lua`) & Prose (`packs/prose.lua`)

| Tool | Role | Binary on `PATH` | Notes |
| --- | --- | --- | --- |
| `lua_ls` / `stylua` / `selene` | Lua | `lua-language-server`, `stylua`, `selene` | Paired with `lazydev.nvim` |
| `nixd` / `nixfmt` | Nix | `nixd`, `nixfmt` | Explicit stdin `-` flag configured |
| `bashls` / `shfmt` / `shellcheck` | Shell | `bash-language-server`, `shfmt`, `shellcheck` | |
| `basedpyright` / `pyright` / `ruff` | Python | `basedpyright-langserver`, `ruff` | `basedpyright` supersedes `pyright` |
| `tombi` / `yamlls` / `yamllint` / `sqls` / `zls` / `phpactor` | Misc | matching binaries | |
| `marksman` | Markdown LSP | `marksman` | Format-on-save disabled for Markdown (manual `<leader>lf`) |
| `tinymist` / `typstyle` | Typst LSP & Format | `tinymist`, `typstyle` | `typst-preview.nvim` reuses host `tinymist` |

## External Tool Integrations

| Tool | Trigger | Behavior when present | Behavior when absent |
| --- | --- | --- | --- |
| **Rex** | `TERM_PROGRAM=rex` + `rex` on `PATH` | `:Lazygit`, `:Diffbandit`, `<leader>tt`/`<leader>tv` open Rex blocks (`rex run` / `rex split`) | Falls back to native Neovim floating/split terminal |
| **Lazygit** | `<leader>gg` / `:Lazygit` | Opens at git repository root | Clean warning notification |
| **Diffbandit** | `<leader>gd` / `:Diffbandit` | Opens standalone `diffbandit` at git repository root | Clean warning notification |
| **Wakatime / Wakapi** | Automatic (`BufEnter`/`InsertLeave`/`BufWritePost`) | Async pure-Lua heartbeat via `wakatime-cli` when `~/.wakatime.cfg` exists | Completely inactive, 0 ms overhead |
