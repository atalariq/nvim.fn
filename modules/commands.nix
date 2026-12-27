# Small Lua glue that cannot be expressed as a mapping or an option.
# Shared commands (:Bdelete, :YankRef, :YankRefText, and the #is-mise?
# treesitter predicate) come directly from config/nvim/lua/ so both profiles
# share one implementation.
{ lib, ... }:
let
  inherit (lib.nvim.dag) entryAnywhere;
in
{
  vim.luaConfigRC.dotfilesCommands = entryAnywhere ''
    do
      ${builtins.readFile ../config/nvim/lua/queries.lua}
    end
    ;(function()
      ${builtins.readFile ../config/nvim/lua/yankref.lua}
    end)()
    ;(function()
      ${builtins.readFile ../config/nvim/lua/buffers.lua}
    end)()

    -- Lazygit in a floating terminal at the file's repository root. Toggleterm
    -- is required on first use, so startup does not pay for it.
    local function dotfiles_repo_root()
      local name = vim.api.nvim_buf_get_name(0)
      local dir = name ~= "" and vim.fn.fnamemodify(name, ":p:h") or vim.fn.getcwd()
      local out = vim.fn.systemlist({ "git", "-C", dir, "rev-parse", "--show-toplevel" })
      if vim.v.shell_error == 0 and out[1] and out[1] ~= "" then
        return out[1]
      end
      return vim.fn.getcwd()
    end

    vim.api.nvim_create_user_command("Lazygit", function()
      if vim.fn.executable("lazygit") == 0 then
        vim.notify("lazygit is not on PATH", vim.log.levels.ERROR)
        return
      end
      local Terminal = require("toggleterm.terminal").Terminal
      Terminal:new({
        cmd = "lazygit",
        dir = dotfiles_repo_root(),
        direction = "float",
        hidden = true,
      }):toggle()
    end, { desc = "Open lazygit at the repository root" })

    vim.api.nvim_create_user_command("FormatToggle", function()
      vim.g.nvf_format_save = not vim.g.nvf_format_save
      vim.notify("format-on-save " .. (vim.g.nvf_format_save and "enabled" or "disabled"))
    end, { desc = "Toggle conform format-on-save globally" })

    -- Floating keymap cheatsheet.
    local cheatsheet_win = nil
    local cheatsheet_lines = {
      "# Neovim Keymaps",
      "",
      "Leader: `<Space>`  |  Local leader: `\\`  |  Close: `q` or `<Esc>`",
      "",
      "## Insert",
      "- `jk` / `kj`          Leave insert mode",
      "- `<C-s>`              Save buffer",
      "",
      "## Find & Navigation",
      "- `<leader><leader>`   Buffers",
      "- `<leader>ff`         Find files",
      "- `<leader>fg`         Live grep",
      "- `<leader>fw`         Grep word under cursor",
      "- `<leader>fb` / `fo`  Buffers / old files",
      "- `<leader>fh` / `fk`  Help tags / keymaps",
      "- `<leader>fd` / `fD`  Document / workspace diagnostics",
      "- `<leader>fq`         Quickfix",
      "",
      "## Files & Buffers",
      "- `<leader>e` / `E`    Oil file explorer (here)",
      "- `<leader>bn` / `bv`  New buffer / vertical split",
      "- `<leader>bd`         Close buffer (keep split)",
      "- `<Tab>` / `<S-Tab>`  Next / previous buffer",
      "- `<leader>w` / `q`    Save / quit",
      "- `<leader>sr`         Search and replace (grug-far)",
      "- `<leader>ud`         Undo history",
      "- `<leader>ul`         Toggle diagnostic virtual lines / text",
      "- `<leader>uw`         Toggle line wrap",
      "- `<leader>cd`         Cd to project root",
      "",
      "## Movement & Editing",
      "- `<C-h/j/k/l>`        Move between windows",
      "- `<C-u>` / `<C-d>`    Half page up / down (centered)",
      "- `n` / `N`            Next / prev search (centered)",
      "- `<leader>yr` / `yR`  Yank path:line (with fenced text)",
      "",
      "## LSP, Git & Terminal",
      "- `gd` / `K`           Definition / hover",
      "- `<leader>ca`         Code action",
      "- `<leader>cr` / `cR`  Rename (preview / LSP)",
      "- `<leader>o`          Aerial outline",
      "- `]h` / `[h`          Next / prev git hunk",
      "- `<leader>gg`         Lazygit at repo root",
      "- `<leader>tt/tv/tf`   Terminal (horizontal / vertical / float)",
      "- `<leader>ss` / `sl`  Save / load session",
      "- `<leader>?`          Toggle this cheatsheet (`:Cheatsheet`)",
    }

    local function toggle_cheatsheet()
      if cheatsheet_win and vim.api.nvim_win_is_valid(cheatsheet_win) then
        vim.api.nvim_win_close(cheatsheet_win, true)
        cheatsheet_win = nil
        return
      end

      local buf = vim.api.nvim_create_buf(false, true)
      vim.bo[buf].buftype = "nofile"
      vim.bo[buf].bufhidden = "wipe"
      vim.bo[buf].swapfile = false
      vim.bo[buf].filetype = "markdown"
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, cheatsheet_lines)
      vim.bo[buf].modifiable = false

      local max_line = 0
      for _, line in ipairs(cheatsheet_lines) do
        if #line > max_line then
          max_line = #line
        end
      end
      local width = math.min(math.max(max_line + 4, 52), math.max(vim.o.columns - 6, 20))
      local height = math.min(#cheatsheet_lines + 2, math.max(vim.o.lines - 6, 10))
      local row = math.max(math.floor((vim.o.lines - height) / 2) - 1, 0)
      local col = math.max(math.floor((vim.o.columns - width) / 2), 0)

      local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
        title = " Cheatsheet ",
        title_pos = "center",
      })
      vim.wo[win].wrap = true
      vim.wo[win].cursorline = false
      cheatsheet_win = win

      local function close()
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_close(win, true)
        end
        if cheatsheet_win == win then
          cheatsheet_win = nil
        end
      end
      vim.keymap.set("n", "q", close, { buffer = buf, silent = true, nowait = true, desc = "Close cheatsheet" })
      vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true, nowait = true, desc = "Close cheatsheet" })
    end

    vim.api.nvim_create_user_command("Cheatsheet", toggle_cheatsheet, {
      desc = "Toggle floating keymap cheatsheet",
    })

    -- Defer loading fzf-lua until a UI select actually needs it.
    local fzf_ready = false
    local native_select = vim.ui.select
    vim.ui.select = function(items, opts, on_choice)
      if not fzf_ready then
        local ok, fzf = pcall(require, "fzf-lua")
        if ok then
          fzf.register_ui_select()
          fzf_ready = true
        else
          return native_select(items, opts, on_choice)
        end
      end
      vim.ui.select(items, opts, on_choice)
    end
  '';
}
