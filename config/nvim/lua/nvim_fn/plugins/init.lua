-- Full-profile plugin setup using lz.n for lazy loading and minimal startup work.
-- Works identically under Nix (mnw) and portable full mode (NVIM_FN_PACK=full).
local M = {}

local function has_module(name)
  return pcall(require, name)
end

local function setup_eager_mini(cfg)
  if has_module("mini.icons") then
    require("mini.icons").setup({ style = cfg.nerd_font and "glyph" or "ascii" })
  end
  if has_module("mini.statusline") then
    require("mini.statusline").setup({})
  end
  if has_module("mini.tabline") then
    require("mini.tabline").setup({ show_icons = cfg.nerd_font })
  end
  if has_module("mini.surround") then
    -- Moved to gs* so flash.nvim owns bare `s` with zero timeout collision.
    require("mini.surround").setup({
      search_method = "cover_or_nearest",
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        suffix_last = "l",
        suffix_next = "n",
      },
    })
  end
  -- Defer editing-only mini modules until UI settles so cold startup stays fast.
  vim.api.nvim_create_autocmd("UIEnter", {
    group = vim.api.nvim_create_augroup("nvim_fn_mini_deferred", { clear = true }),
    once = true,
    callback = function()
      if has_module("mini.ai") then
        require("mini.ai").setup({
          n_lines = 500,
          mappings = { around_next = "aa", inside_next = "ii" },
        })
      end
      if has_module("mini.align") then
        require("mini.align").setup({
          mappings = { start = "ga", start_with_preview = "gA" },
        })
      end
      if has_module("mini.move") then
        require("mini.move").setup({})
      end
      if has_module("mini.splitjoin") then
        require("mini.splitjoin").setup({})
      end
      if has_module("mini.bracketed") then
        require("mini.bracketed").setup({})
      end
    end,
  })
end

local function setup_oil(cfg)
  -- Eager setup (<2 ms) so `nvim .` and `:edit <dir>` always open Oil instead of netrw.
  if not has_module("oil") then
    return
  end
  require("oil").setup({
    default_file_explorer = true,
    delete_to_trash = true,
    columns = cfg.nerd_font and { "icon" } or {},
    view_options = { show_hidden = true },
    keymaps = {
      ["q"] = "actions.close",
      ["<C-t>"] = "actions.select_tab",
      ["<C-v>"] = "actions.select_vsplit",
      ["<C-s>"] = "actions.select_split",
      ["<BS>"] = "actions.parent",
      ["g."] = "actions.toggle_hidden",
    },
  })
end

local function setup_ui_select()
  local fzf_ready = false
  local native_select = vim.ui.select
  local wrapper
  wrapper = function(items, opts, on_choice)
    if not fzf_ready then
      local ok, fzf = pcall(require, "fzf-lua")
      if ok and pcall(fzf.register_ui_select) then
        fzf_ready = true
      else
        return native_select(items, opts, on_choice)
      end
    end
    if vim.ui.select ~= wrapper then
      return vim.ui.select(items, opts, on_choice)
    end
    return native_select(items, opts, on_choice)
  end
  vim.ui.select = wrapper
end

local function render_markdown_opts(cfg)
  -- Public default-off config (no private render-markdown.state mutation).
  local opts = {
    enabled = false,
    preset = "none",
    render_modes = { "n", "c" },
    anti_conceal = { enabled = true },
    latex = { enabled = false },
    nested = false,
  }
  if not cfg.nerd_font then
    opts.heading = { icons = {}, signs = {}, sign = false }
    opts.checkbox = {
      unchecked = { icon = "[ ]" },
      checked = { icon = "[x]" },
      custom = { todo = { rendered = "[ ]" } },
    }
    opts.link = { enabled = false }
  end
  return opts
end

function M.setup(cfg, packs)
  -- Quiet manual completion default (toggle with <leader>uc).
  if vim.g.nvim_fn_cmp_auto == nil then
    vim.g.nvim_fn_cmp_auto = false
  end
  if vim.g.nvim_fn_format_save == nil then
    vim.g.nvim_fn_format_save = true
  end

  vim.api.nvim_create_user_command("FormatToggle", function(opts)
    if opts.bang then
      local cur = vim.b.nvim_fn_format_save
      if cur == nil then
        vim.b.nvim_fn_format_save = not vim.g.nvim_fn_format_save
      else
        vim.b.nvim_fn_format_save = not cur
      end
      vim.notify("buffer format-on-save " .. (vim.b.nvim_fn_format_save and "enabled" or "disabled"))
    else
      vim.g.nvim_fn_format_save = not vim.g.nvim_fn_format_save
      vim.notify("global format-on-save " .. (vim.g.nvim_fn_format_save and "enabled" or "disabled"))
    end
  end, { bang = true, desc = "Toggle conform format-on-save (global, or buffer with !)" })

  setup_eager_mini(cfg)
  setup_oil(cfg)
  setup_ui_select()

  local ok_lzn, lzn = pcall(require, "lz.n")
  if not ok_lzn then
    return
  end

  local selene_cfg = vim.api.nvim_get_runtime_file("selene.toml", false)[1]
  local format_skip = packs.format_on_save_skip or {}

  local specs = {
    {
      "blink.cmp",
      event = { "InsertEnter", "CmdlineEnter" },
      after = function()
        local completion = {
          ghost_text = { enabled = false },
          menu = {
            auto_show = function()
              return vim.g.nvim_fn_cmp_auto == true
            end,
          },
          documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
          },
        }
        if not cfg.nerd_font then
          completion.menu.draw = { columns = { { "label", "label_description" } } }
        end
        require("blink.cmp").setup({
          keymap = {
            preset = "super-tab",
            ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
            ["<CR>"] = { "accept", "fallback" },
          },
          appearance = cfg.nerd_font and { nerd_font_variant = "mono" } or {},
          fuzzy = {
            implementation = "prefer_rust",
            prebuilt_binaries = { download = false },
          },
          completion = completion,
          signature = { enabled = true },
          sources = {
            default = { "lazydev", "lsp", "path", "snippets", "buffer" },
            providers = {
              lazydev = {
                name = "LazyDev",
                module = "lazydev.integrations.blink",
                score_offset = 100,
              },
              snippets = {
                opts = {
                  friendly_snippets = true,
                  search_paths = { cfg.snippets_path },
                },
              },
            },
          },
          cmdline = {
            keymap = {
              preset = "cmdline",
              ["<CR>"] = { "accept_and_enter", "fallback" },
              ["<Down>"] = { "select_next", "fallback" },
              ["<Up>"] = { "select_prev", "fallback" },
            },
          },
        })
      end,
    },
    {
      "fzf-lua",
      cmd = { "FzfLua" },
      after = function()
        require("fzf-lua").setup({
          "borderless",
          fzf_colors = { true, bg = { "bg", "PmenuSbar" } },
          winopts = { border = "rounded" },
        })
      end,
    },
    {
      "conform.nvim",
      event = { "BufWritePre" },
      cmd = { "ConformInfo" },
      after = function()
        -- Single-pass format_on_save ONLY (no format_after_save double-formatting).
        require("conform").setup({
          formatters_by_ft = packs.formatters or {},
          default_format_opts = { lsp_format = "fallback" },
          format_on_save = function(bufnr)
            local ft = vim.bo[bufnr].filetype
            if format_skip[ft] then
              return nil
            end
            if vim.b[bufnr].nvim_fn_format_save == false then
              return nil
            end
            if vim.b[bufnr].nvim_fn_format_save == nil and not vim.g.nvim_fn_format_save then
              return nil
            end
            return { timeout_ms = 500, lsp_format = "fallback" }
          end,
          formatters = {
            nixfmt = {
              args = function(_, ctx)
                return { "--indent=" .. ctx.shiftwidth, "-" }
              end,
            },
            tombi = {
              args = { "format", "--stdin-filename", "$FILENAME", "-" },
            },
          },
        })
      end,
    },
    {
      "nvim-lint",
      event = { "BufWritePost" },
      after = function()
        local lint = require("lint")
        lint.linters_by_ft = packs.linters or {}
        if selene_cfg and lint.linters.selene then
          lint.linters.selene.args = { "--config", selene_cfg }
        end

        local function try_available(bufnr)
          local ft = vim.bo[bufnr].filetype
          local available = {}
          for _, name in ipairs(lint.linters_by_ft[ft] or {}) do
            local linter = lint.linters[name]
            if type(linter) == "function" then
              linter = linter()
            end
            if linter then
              local cmd = type(linter.cmd) == "function" and linter.cmd() or linter.cmd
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

        vim.api.nvim_create_autocmd("BufWritePost", {
          group = vim.api.nvim_create_augroup("nvim_fn_lint", { clear = true }),
          callback = function(ev)
            try_available(ev.buf)
          end,
        })
        try_available(vim.api.nvim_get_current_buf())
      end,
    },
    {
      "gitsigns.nvim",
      event = { "BufReadPre", "BufNewFile" },
      cmd = { "Gitsigns" },
      keys = {
        {
          "]h",
          function()
            if vim.wo.diff then
              return "]c"
            end
            vim.schedule(function()
              require("gitsigns").nav_hunk("next")
            end)
            return "<Ignore>"
          end,
          expr = true,
          desc = "Next git hunk",
        },
        {
          "[h",
          function()
            if vim.wo.diff then
              return "[c"
            end
            vim.schedule(function()
              require("gitsigns").nav_hunk("prev")
            end)
            return "<Ignore>"
          end,
          expr = true,
          desc = "Previous git hunk",
        },
      },
      after = function()
        require("gitsigns").setup({})
      end,
    },
    {
      "flash.nvim",
      keys = {
        { "s", function() require("flash").jump() end, mode = { "n", "x", "o" }, desc = "Flash" },
        { "S", function() require("flash").treesitter() end, mode = { "n", "x", "o" }, desc = "Flash Treesitter" },
        { "r", function() require("flash").remote() end, mode = "o", desc = "Remote Flash" },
        { "R", function() require("flash").treesitter_search() end, mode = { "o", "x" }, desc = "Treesitter Search" },
        { "<c-s>", function() require("flash").toggle() end, mode = "c", desc = "Toggle Flash Search" },
      },
      after = function()
        require("flash").setup({})
      end,
    },
    {
      "trouble.nvim",
      cmd = { "Trouble" },
      keys = {
        { "<leader>xd", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Document diagnostics (Trouble)" },
        { "<leader>xD", "<cmd>Trouble diagnostics toggle<cr>", desc = "Workspace diagnostics (Trouble)" },
        { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Document symbols (Trouble)" },
        { "<leader>xr", "<cmd>Trouble lsp_references toggle<cr>", desc = "LSP references (Trouble)" },
        { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix (Trouble)" },
        { "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Loclist (Trouble)" },
      },
      after = function()
        require("trouble").setup({})
      end,
    },
    {
      "quicker.nvim",
      ft = "qf",
      keys = {
        { "<leader>xx", function() require("quicker").toggle() end, desc = "Toggle quickfix (quicker)" },
        { "<leader>xX", function() require("quicker").toggle({ loclist = true }) end, desc = "Toggle loclist (quicker)" },
      },
      after = function()
        require("quicker").setup({})
      end,
    },
    {
      "dropbar.nvim",
      event = { "BufReadPost", "BufNewFile" },
      after = function()
        require("dropbar").setup({})
      end,
    },
    {
      "fidget.nvim",
      event = "LspAttach",
      after = function()
        require("fidget").setup({})
      end,
    },
    {
      "nvim-treesitter-context",
      event = { "BufReadPost", "BufNewFile" },
      cmd = { "TSContext" },
      after = function()
        require("treesitter-context").setup({
          max_lines = 3,
          multiline_threshold = 20,
        })
      end,
    },
    {
      "nvim-ts-autotag",
      ft = { "html", "xml", "javascriptreact", "typescriptreact", "astro", "svelte", "vue" },
      after = function()
        require("nvim-ts-autotag").setup({})
      end,
    },
    {
      "nvim-autopairs",
      event = "InsertEnter",
      after = function()
        require("nvim-autopairs").setup({})
      end,
    },
    {
      "grug-far.nvim",
      cmd = { "GrugFar" },
      after = function()
        require("grug-far").setup({})
      end,
    },
    {
      "harpoon2",
      keys = {
        { "<leader>ha", function() require("harpoon"):list():add() end, desc = "Harpoon add file" },
        { "<leader>hl", function() local h = require("harpoon"); h.ui:toggle_quick_menu(h:list()) end, desc = "Harpoon menu" },
        { "<leader>h1", function() require("harpoon"):list():select(1) end, desc = "Harpoon file 1" },
        { "<leader>h2", function() require("harpoon"):list():select(2) end, desc = "Harpoon file 2" },
        { "<leader>h3", function() require("harpoon"):list():select(3) end, desc = "Harpoon file 3" },
        { "<leader>h4", function() require("harpoon"):list():select(4) end, desc = "Harpoon file 4" },
      },
      after = function()
        require("harpoon"):setup({})
      end,
    },
    {
      "dial.nvim",
      keys = {
        { "<C-a>", function() require("dial.map").manipulate("increment", "normal") end, mode = "n", desc = "Increment" },
        { "<C-x>", function() require("dial.map").manipulate("decrement", "normal") end, mode = "n", desc = "Decrement" },
        { "g<C-a>", function() require("dial.map").manipulate("increment", "gnormal") end, mode = "n", desc = "Increment sequence" },
        { "g<C-x>", function() require("dial.map").manipulate("decrement", "gnormal") end, mode = "n", desc = "Decrement sequence" },
        { "<C-a>", function() require("dial.map").manipulate("increment", "visual") end, mode = "x", desc = "Increment" },
        { "<C-x>", function() require("dial.map").manipulate("decrement", "visual") end, mode = "x", desc = "Decrement" },
        { "g<C-a>", function() require("dial.map").manipulate("increment", "gvisual") end, mode = "x", desc = "Increment sequence" },
        { "g<C-x>", function() require("dial.map").manipulate("decrement", "gvisual") end, mode = "x", desc = "Decrement sequence" },
      },
      after = function()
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
      end,
    },
    {
      "inc-rename.nvim",
      cmd = { "IncRename" },
      keys = {
        {
          "<leader>cr",
          function()
            return ":IncRename " .. vim.fn.expand("<cword>")
          end,
          expr = true,
          desc = "Rename with preview",
        },
      },
      after = function()
        require("inc_rename").setup({})
      end,
    },
    {
      "lazydev.nvim",
      ft = "lua",
      after = function()
        require("lazydev").setup({})
      end,
    },
    {
      "which-key.nvim",
      event = "DeferredUIEnter",
      cmd = { "WhichKey" },
      after = function()
        local wk = require("which-key")
        wk.setup({
          preset = "modern",
          win = { border = "rounded" },
        })
        wk.add({
          { "<leader>b", group = "Buffers" },
          { "<leader>c", group = "Code / LSP" },
          { "<leader>f", group = "Find" },
          { "<leader>g", group = "Git / Diff" },
          { "<leader>h", group = "Harpoon" },
          { "<leader>m", group = "Markdown / Typst" },
          { "<leader>s", group = "Sessions / Search" },
          { "<leader>t", group = "Terminal" },
          { "<leader>u", group = "Toggles" },
          { "<leader>x", group = "Diagnostics / QF" },
          { "<leader>y", group = "Yank refs" },
        })
      end,
    },
  }

  if cfg.packs and cfg.packs.rust then
    specs[#specs + 1] = {
      "crates.nvim",
      event = { "BufRead Cargo.toml" },
      after = function()
        require("crates").setup({
          lsp = {
            enabled = true,
            actions = true,
            completion = true,
            hover = true,
          },
        })
      end,
    }
  end

  if cfg.packs and cfg.packs.prose then
    specs[#specs + 1] = {
      "render-markdown.nvim",
      ft = "markdown",
      cmd = { "RenderMarkdown" },
      after = function()
        require("render-markdown").setup(render_markdown_opts(cfg))
      end,
    }
    specs[#specs + 1] = {
      "typst-preview.nvim",
      ft = "typst",
      cmd = { "TypstPreview", "TypstPreviewToggle", "TypstPreviewStop" },
      after = function()
        require("typst-preview").setup({
          dependencies_bin = {
            tinymist = "tinymist",
            websocat = "websocat",
          },
        })
      end,
    }
    specs[#specs + 1] = {
      "img-clip.nvim",
      cmd = { "PasteImage" },
      after = function()
        require("img-clip").setup({
          default = {
            relative_to_current_file = true,
            dir_path = "assets",
            prompt_for_file_name = true,
            show_dir_path_in_prompt = true,
          },
          filetypes = {
            typst = { template = '#image("$FILE_PATH")' },
          },
        })
      end,
    }
  end

  lzn.load(specs)
  local ok_ar, ar = pcall(require, "lzn-auto-require")
  if ok_ar then
    ar.enable()
  end
end

return M
