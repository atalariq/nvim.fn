# Build-time editor behavior lives here and in the adjacent modules.
# `config/nvim-fn/` holds native runtime data, not a separate init.lua.
#
# Curried: the outer arguments are ours (the runtime tree path and the Nerd Font
# switch), the inner ones are supplied by nvf's module system. The kernel takes
# `runtime` so the blink snippet source can read `<runtime>/snippets` directly
# instead of a parallel linkFarm - in live mode that makes snippets editable
# without a rebuild. `nerdFont` feeds both `vim.g.have_nerd_font` and every
# glyph-dependent setup below.
{
  runtime,
  nerdFont ? true,
}:
{ pkgs, lib, ... }:
let
  inherit (lib.generators) mkLuaInline;

  renderMarkdownOpts =
    lib.recursiveUpdate
      {
        enabled = true;
        preset = "none";
        render_modes = [
          "n"
          "c"
        ];
        anti_conceal.enabled = true;
        latex.enabled = false;
        nested = false;
        # The plugin has no public "default off per buffer" switch; its attach
        # hook runs before the first render, so flipping the buffer config here
        # keeps normal markdown raw while leaving preview buffers rendered.
        on.attach = mkLuaInline ''
          function(ctx)
            if vim.bo[ctx.buf].buftype == "" then
              require("render-markdown.state").get(ctx.buf).enabled = false
            end
          end
        '';
      }
      (
        lib.optionalAttrs (!nerdFont) {
          heading = {
            icons = [ ];
            signs = [ ];
            sign = false;
          };
          checkbox = {
            unchecked.icon = "[ ]";
            checked.icon = "[x]";
            custom.todo.rendered = "[ ]";
          };
          link.enabled = false;
          callout =
            lib.genAttrs
              [
                "note"
                "tip"
                "important"
                "warning"
                "caution"
                "abstract"
                "summary"
                "tldr"
                "info"
                "todo"
                "hint"
                "success"
                "check"
                "done"
                "question"
                "help"
                "faq"
                "attention"
                "failure"
                "fail"
                "missing"
                "danger"
                "error"
                "bug"
                "example"
                "quote"
                "cite"
              ]
              (name: {
                rendered = "[!${lib.toUpper name}]";
              });
        }
      );
in
{
  imports = [
    (import ./core.nix { inherit nerdFont; })
    ./maps.nix
    ./commands.nix
  ];

  vim = {
    # A host may install a separate `vim` editor, so the aliases stay off.
    viAlias = false;
    vimAlias = false;

    # Breadcrumbs and LSP progress. Both are UI only; no toolchain.
    ui.dropbar-nvim.enable = true;
    visuals.fidget-nvim.enable = true;

    # Server definitions for the PATH-based loader in
    # config/nvim-fn/after/plugin/90-lsp-local.lua. The package itself ships no
    # language servers.
    startPlugins = [ pkgs.vimPlugins.nvim-lspconfig ];

    # Only the binaries the editor itself calls. Language servers, formatters
    # and linters come from the project or the user layer. Clipboard providers
    # (wl-clipboard, pbcopy) belong to the host.
    extraPackages = with pkgs; [
      git
      ripgrep
      fd
      fzf
      lazygit
    ];

    lsp = {
      enable = true;
      # Conform formats every save and falls back to LSP when no formatter is
      # configured. <leader>ltf toggles it per buffer; :FormatToggle flips the
      # global default.
      formatOnSave = true;
      mappings = {
        goToDefinition = "gd";
        codeAction = "<leader>ca";
        renameSymbol = "<leader>cR";
      };
      inlayHints.enable = false; # idempotent per-buffer branch lives in core.nix
      trouble.enable = true;
    };

    treesitter = {
      enable = true;
      # Legacy nvim-ts-autotag parity for html.
      autotagHtml = true;
      # Native async treesitter folding (0.11+; this pin is 0.13).
      fold = true;
      # Keep the enclosing function or block visible while scrolling.
      context = {
        enable = true;
        setupOpts = {
          max_lines = 3;
          multiline_threshold = 20;
        };
      };
      # KDL is injected from #USAGE comments by the live after/queries tree.
      # The rest are the grammars this configuration edits or reviews.
      grammars = [
        pkgs.tree-sitter-grammars.tree-sitter-kdl
      ]
      ++ (with pkgs.vimPlugins.nvim-treesitter.grammarPlugins; [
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
        query
        rust
        toml
        tsx
        typescript
        typst
        vim
        yaml
      ]);
    };

    autocomplete.blink-cmp = {
      enable = true;
      friendly-snippets.enable = true;
      # nvf's default injects a select_next/snippet_forward Tab chain; the
      # owner's legacy behavior is blink's own super-tab preset. Null the
      # injected maps so the preset survives (blink merges explicit maps over
      # presets).
      mappings.next = null;
      mappings.previous = null;
      setupOpts = {
        keymap = {
          preset = "super-tab";
        };
        appearance = lib.optionalAttrs nerdFont {
          nerd_font_variant = "mono";
        };
        completion = {
          ghost_text.enabled = true;
          documentation = {
            auto_show = true;
            auto_show_delay_ms = 200;
          };
        }
        // lib.optionalAttrs (!nerdFont) {
          menu.draw.columns = [
            [
              "label"
              "label_description"
            ]
          ];
        };
        signature.enabled = true;
        sources = {
          default = lib.mkForce [
            "lazydev"
            "lsp"
            "path"
            "snippets"
            "buffer"
          ];
          providers = {
            lazydev = {
              name = "LazyDev";
              module = "lazydev.integrations.blink";
              score_offset = 100;
            };
            snippets.opts = {
              friendly_snippets = true;
              search_paths = [ "${runtime}/snippets" ];
            };
          };
        };
        cmdline = {
          keymap = {
            preset = "cmdline";
            "<CR>" = [
              "accept_and_enter"
              "fallback"
            ];
            "<Down>" = [
              "select_next"
              "fallback"
            ];
            "<Up>" = [
              "select_prev"
              "fallback"
            ];
          };
        };
      };
    };
    fzf-lua = {
      enable = true;
      profile = "borderless";
      # The profile sets four colours; `true` derives the rest from the
      # colorscheme instead of the shell's FZF_DEFAULT_OPTS. A bare { true }
      # would replace the profile's four, so repeat its panel colour here.
      setupOpts.fzf_colors = mkLuaInline ''{ true, bg = { "bg", "PmenuSbar" } }'';
    };
    projects.project-nvim.enable = true;
    utility.undotree.enable = true;
    utility.outline.aerial-nvim = {
      enable = true;
      mappings.toggle = "<leader>o";
      setupOpts.nerd_font = nerdFont;
    };
    binds.whichKey.enable = true;
    formatter.conform-nvim = {
      enable = true;
      setupOpts.formatters_by_ft = {
        bash = [ "shfmt" ];
        css = [ "prettier" ];
        html = [ "prettier" ];
        javascript = [ "prettier" ];
        javascriptreact = [ "prettier" ];
        json = [ "prettier" ];
        lua = [ "stylua" ];
        markdown = [ "prettier" ];
        nix = [ "nixfmt" ];
        python = [ "ruff_format" ];
        rust = [ "rustfmt" ];
        sh = [ "shfmt" ];
        toml = [ "tombi" ];
        typescript = [ "prettier" ];
        typescriptreact = [ "prettier" ];
        typst = [ "typstyle" ];
        yaml = [ "prettier" ];
      };
      # nvf's presets predate the current CLI flags: nixfmt now needs an
      # explicit stdin marker, and tombi renamed --stdin-filepath to
      # --stdin-filename. Force the corrected argument lists so conform stops
      # writing formatter errors to ~/.local/state/nvf/conform.log.
      setupOpts.formatters = {
        nixfmt.args = lib.mkForce (
          lib.generators.mkLuaInline ''
            function(self, ctx)
              return { "--indent=" .. ctx.shiftwidth, "-" }
            end
          ''
        );
        tombi.args = lib.mkForce [
          "format"
          "--stdin-filename"
          "$FILENAME"
          "-"
        ];
      };
    };
    diagnostics.nvim-lint = {
      enable = true;
      linters_by_ft = {
        bash = [ "shellcheck" ];
        javascript = [ "eslint" ];
        javascriptreact = [ "eslint" ];
        lua = [ "selene" ];
        python = [ "ruff" ];
        sh = [ "shellcheck" ];
        typescript = [ "eslint" ];
        typescriptreact = [ "eslint" ];
        yaml = [ "yamllint" ];
      };
      # nvim-lint runs every configured linter; skip the ones the project does
      # not provide instead of failing on save.
      lint_function = mkLuaInline ''
        function(buf)
          local ft = vim.bo[buf].filetype
          local lint = require("lint")
          local available = {}
          for _, name in ipairs(lint.linters_by_ft[ft] or {}) do
            local linter = lint.linters[name]
            if type(linter) == "function" then
              linter = linter()
            end
            if linter then
              local cmd = linter.cmd
              if type(cmd) == "function" then
                cmd = cmd()
              end
              local bin = type(cmd) == "string" and cmd or (type(cmd) == "table" and cmd[1]) or nil
              if bin == nil or vim.fn.executable(bin) == 1 then
                available[#available + 1] = name
              end
            end
          end
          if #available > 0 then
            lint.try_lint(available)
          end
        end
      '';
      linters.selene.args = [
        "--config"
        (
          if builtins.isPath runtime && builtins.pathExists (runtime + "/selene.toml") then
            "${runtime}/selene.toml"
          else
            "${../config/nvim/selene.toml}"
        )
      ];
    };
    utility.guess-indent-nvim.enable = true;

    # Label-jumping. `navigation.flash` does not exist in this nvf pin; the
    # real option is `utility.motion.flash-nvim` (nvf's spider module is absent
    # from this pin, so that add was dropped).
    utility.motion.flash-nvim.enable = true;

    git.gitsigns = {
      enable = true;
      mappings = {
        nextHunk = "]h";
        previousHunk = "[h";
      };
    };

    # mini.surround replaces nvim-surround so the legacy sa/sd/sr maps stay.
    utility.surround.enable = false;
    mini.surround = {
      enable = true;
      setupOpts = {
        search_method = "cover_or_nearest";
        mappings = {
          add = "sa";
          delete = "sd";
          find = "sf";
          find_left = "sF";
          highlight = "sh";
          replace = "sr";
          suffix_last = "l";
          suffix_next = "n";
        };
      };
    };
    mini.ai = {
      enable = true;
      setupOpts = {
        n_lines = 500;
        mappings = {
          around_next = "aa";
          inside_next = "ii";
        };
      };
    };
    mini.align = {
      enable = true;
      setupOpts.mappings = {
        start = "ga";
        start_with_preview = "gA";
      };
    };
    mini.move.enable = true;
    mini.splitjoin.enable = true;
    mini.bracketed.enable = true;
    mini.bufremove.enable = true;
    terminal.toggleterm.enable = true;

    navigation.harpoon = {
      enable = true;
      # nvf defaults claim <C-e>/<C-j>/<C-k>/<C-l>/<C-;>, which are window and
      # cursor keys; keep harpoon inside its own leader namespace.
      mappings = {
        markFile = "<leader>ha";
        listMarks = "<leader>hl";
        file1 = "<leader>h1";
        file2 = "<leader>h2";
        file3 = "<leader>h3";
        file4 = "<leader>h4";
      };
    };

    # ── Visuals ────────────────────────────────────────────────────────────
    # mini.* inherits the standard highlight groups, so Stylix colours it with
    # no extra theme glue.
    mini.statusline.enable = true;
    mini.tabline = {
      enable = true;
      setupOpts.show_icons = nerdFont;
    };
    mini.icons = {
      enable = true;
      setupOpts.style = if nerdFont then "glyph" else "ascii";
    };
    autopairs.nvim-autopairs.enable = true;

    # inc-rename previews the LSP rename in the buffer before it applies.
    extraPlugins.inc-rename = {
      package = pkgs.vimPlugins.inc-rename-nvim;
      setup = "require('inc_rename').setup({})";
    };

    # lazydev adds the Neovim Lua API to the project's lua-language-server.
    extraPlugins.lazydev = {
      package = pkgs.vimPlugins.lazydev-nvim;
      setup = "require('lazydev').setup({})";
    };

    # Spell dictionaries as a data-only plugin: compiled `.spl` files on the
    # runtimepath are what Neovim reads (hunspell sources are not accepted).
    extraPlugins.dotfiles-spell = {
      package = pkgs.vimUtils.buildVimPlugin {
        pname = "dotfiles-spell";
        version = "2026-10-31";
        src = pkgs.linkFarm "dotfiles-spell" [
          {
            name = "spell/en.utf-8.spl";
            path = pkgs.fetchurl {
              url = "https://ftp.nluug.nl/pub/vim/runtime/spell/en.utf-8.spl";
              sha256 = "0w1h9lw2c52is553r8yh5qzyc9dbbraa57w9q0r9v8xn974vvjpy";
            };
          }
          {
            name = "spell/id.utf-8.spl";
            path = pkgs.fetchurl {
              url = "https://ftp.nluug.nl/pub/vim/runtime/spell/id.utf-8.spl";
              sha256 = "0jzb0lj2zvijh340j0vnxxnicrqq48fmxg9ra8qnynd08wn4kmki";
            };
          }
        ];
      };
      setup = ""; # data-only plugin
    };

    extraPlugins.dial = {
      package = pkgs.vimPlugins.dial-nvim;
      setup = ''
        local augend = require("dial.augend")
        require("dial.config").augends:register_group({
          default = {
            augend.integer.alias.decimal_int,
            augend.integer.alias.hex,
            augend.date.alias["%Y/%m/%d"],
            augend.date.alias["%Y-%m-%d"],
            augend.constant.alias.en_weekday,
            augend.constant.alias.en_weekday_full,
            augend.constant.alias.bool,
            augend.constant.alias.Bool,
            augend.semver.alias.semver,
          },
        })
      '';
    };

    # ── Lazy loading ───────────────────────────────────────────────────────
    # Heavy or occasional plugins load on their trigger instead of at startup.
    # Keys must match the package pname, which is what lz.n resolves against.
    lazy.plugins = {
      "render-markdown.nvim" = {
        package = pkgs.vimPlugins.render-markdown-nvim;
        # Markdown is read raw first; rendering is a deliberate action.
        ft = "markdown";
        setupModule = "render-markdown";
        setupOpts = renderMarkdownOpts;
        # The plugin directory calls setup() once before lz.n applies our
        # options; that first pass can attach the current buffer with rendering
        # enabled. This second pass makes the initial view raw.
        after = ''
          if vim.bo.buftype == "" and vim.bo.filetype == "markdown" then
            require("render-markdown").buf_disable()
          end
        '';
      };
      "oil.nvim" = {
        package = pkgs.vimPlugins.oil-nvim;
        cmd = "Oil";
        # oil only creates the `:Oil` command inside setup(), so lz.n's stub
        # command is not enough on its own.
        setupModule = "oil";
        setupOpts = {
          default_file_explorer = true;
          delete_to_trash = true;
          columns = lib.optionals nerdFont [ "icon" ];
          view_options.show_hidden = true;
          keymaps = {
            "q" = "actions.close";
            "<C-t>" = "actions.select_tab";
            "<C-v>" = "actions.select_vsplit";
            "<C-s>" = "actions.select_split";
            "<BS>" = "actions.parent";
            "g." = "actions.toggle_hidden";
          };
        };
      };
      "grug-far.nvim" = {
        package = pkgs.vimPlugins.grug-far-nvim;
        cmd = "GrugFar";
      };
      "quicker.nvim" = {
        package = pkgs.vimPlugins.quicker-nvim;
        # quicker has no command at all - it registers its quickfix behaviour
        # from setup() - so there is nothing to lazy-load on.
        lazy = false;
        setupModule = "quicker";
        setupOpts = { };
      };
      "img-clip.nvim" = {
        package = pkgs.vimPlugins.img-clip-nvim;
        cmd = "PasteImage";
        setupModule = "img-clip";
        setupOpts = {
          default = {
            relative_to_current_file = true;
            dir_path = "assets";
            prompt_for_file_name = true;
            show_dir_path_in_prompt = true;
          };
          filetypes.typst.template = "#image(\"$FILE_PATH\")";
        };
      };
    };
  };
}
