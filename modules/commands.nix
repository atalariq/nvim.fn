# Small Lua glue that cannot be expressed as a mapping or an option.
{ lib, ... }:
let
  inherit (lib.nvim.dag) entryAnywhere;
in
{
  vim.luaConfigRC.dotfilesCommands = entryAnywhere ''
    -- mise.toml injections (the after/queries files in the live tree use this
    -- predicate to decide whether a `run` string is shell/TOML/etc.).
    require("vim.treesitter.query").add_predicate("is-mise?", function(_, _, bufnr, _)
      local path = vim.api.nvim_buf_get_name(tonumber(bufnr) or 0)
      local name = vim.fn.fnamemodify(path, ":t")
      return string.match(name, ".*mise.*%.toml$") ~= nil
    end, { force = true, all = false })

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

    -- A file:line reference for an agent prompt. With text, the selected
    -- lines follow in a fenced block.
    local function yank_ref(first, last, with_text)
      local path = vim.api.nvim_buf_get_name(0)
      if path == "" then
        vim.notify("yank-ref: unnamed buffer", vim.log.levels.WARN)
        return
      end
      if first > last then
        first, last = last, first
      end
      local rel = vim.fn.fnamemodify(path, ":.")
      local ref = first == last and (rel .. ":" .. first) or (rel .. ":" .. first .. "-" .. last)
      local out = { ref }
      if with_text then
        local text = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
        local longest = 0
        for _, line in ipairs(text) do
          for run in line:gmatch("`+") do
            if #run > longest then
              longest = #run
            end
          end
        end
        local fence = string.rep("`", math.max(3, longest + 1))
        table.insert(out, "")
        table.insert(out, fence .. vim.bo.filetype)
        vim.list_extend(out, text)
        table.insert(out, fence)
      end
      local text = table.concat(out, "\n")
      pcall(vim.fn.setreg, "+", text)
      vim.fn.setreg('"', text)
      vim.notify("yanked " .. ref)
    end

    vim.api.nvim_create_user_command("YankRef", function(opts)
      yank_ref(opts.line1, opts.line2, false)
    end, { range = true, desc = "Yank path:line to the clipboard" })

    vim.api.nvim_create_user_command("YankRefText", function(opts)
      yank_ref(opts.line1, opts.line2, true)
    end, { range = true, desc = "Yank path:line and the selected text" })

    vim.api.nvim_create_user_command("FormatToggle", function()
      vim.g.nvf_format_save = not vim.g.nvf_format_save
      vim.notify("format-on-save " .. (vim.g.nvf_format_save and "enabled" or "disabled"))
    end, { desc = "Toggle conform format-on-save globally" })

    -- Delete a buffer while keeping the window split layout intact, prompting
    -- before discarding unsaved edits.
    local function smart_bufdelete(bufnr, force)
      bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end

      if not force and vim.bo[bufnr].modified then
        local name = vim.api.nvim_buf_get_name(bufnr)
        local label = name ~= "" and vim.fn.fnamemodify(name, ":~:.") or "[No Name]"
        local choice = vim.fn.confirm(("Save changes to %q?"):format(label), "&Yes\n&No\n&Cancel", 3)
        if choice == 1 then
          local ok = pcall(vim.api.nvim_buf_call, bufnr, function()
            vim.cmd.write()
          end)
          if not ok or vim.bo[bufnr].modified then
            return
          end
        elseif choice == 2 then
          force = true
        else
          return
        end
      end

      local wins = vim.fn.win_findbuf(bufnr)
      if #wins > 0 then
        local replacement
        local alt = vim.fn.bufnr("#")
        if alt > 0 and alt ~= bufnr and vim.api.nvim_buf_is_valid(alt) and vim.bo[alt].buflisted then
          replacement = alt
        else
          for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
            if info.bufnr ~= bufnr and vim.api.nvim_buf_is_valid(info.bufnr) then
              replacement = info.bufnr
              break
            end
          end
        end
        if not replacement then
          replacement = vim.api.nvim_create_buf(true, false)
        end
        for _, win in ipairs(wins) do
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_set_buf(win, replacement)
          end
        end
      end

      if vim.api.nvim_buf_is_valid(bufnr) then
        pcall(vim.api.nvim_buf_delete, bufnr, { force = force or false })
      end
    end

    vim.api.nvim_create_user_command("Bdelete", function(opts)
      smart_bufdelete(0, opts.bang)
    end, { bang = true, desc = "Close buffer while preserving window splits" })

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
