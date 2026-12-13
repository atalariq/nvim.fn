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
