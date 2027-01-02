-- Editor-wide autocommands shared across Nix and portable profiles.
local M = {}

function M.setup(_cfg)
  local autocmd = vim.api.nvim_create_autocmd
  local augroup = vim.api.nvim_create_augroup("nvim_fn", { clear = true })
  local lsp_group = vim.api.nvim_create_augroup("nvim_fn_lsp_hints", { clear = true })
  local ts_group = vim.api.nvim_create_augroup("nvim_fn_treesitter", { clear = true })

  -- Trim trailing whitespace on code buffers while preserving cursor and binary buffers.
  autocmd("BufWritePre", {
    group = augroup,
    desc = "Trim trailing whitespace",
    callback = function(args)
      local buf = vim.bo[args.buf]
      if buf.binary or buf.buftype ~= "" or not buf.modifiable or buf.readonly then
        return
      end
      local ft = buf.filetype
      if ft == "markdown" or ft == "typst" or ft == "text" or ft == "diff" then
        return
      end
      vim.api.nvim_buf_call(args.buf, function()
        local save = vim.fn.getpos(".")
        vim.cmd([[%s/\s\+$//e]])
        vim.fn.setpos(".", save)
      end)
    end,
  })

  -- Create missing parent directories on save.
  autocmd("BufWritePre", {
    group = augroup,
    desc = "Create missing parent directories",
    callback = function(ev)
      if ev.match:match("^%w%w+:[\\/][\\/]") then
        return
      end
      local file = vim.uv.fs_realpath(ev.match) or ev.match
      vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
    end,
  })

  -- Reload files changed externally when returning to Neovim.
  autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
    group = augroup,
    desc = "Reload files changed on disk",
    callback = function()
      if vim.o.buftype ~= "nofile" then
        vim.cmd("checktime")
      end
    end,
  })

  autocmd("FileChangedShellPost", {
    group = augroup,
    desc = "Notify when a buffer was reloaded",
    callback = function()
      vim.notify("File changed on disk; buffer reloaded", vim.log.levels.WARN)
    end,
  })

  autocmd("VimResized", {
    group = augroup,
    desc = "Equalize splits after a resize",
    callback = function()
      local tab = vim.fn.tabpagenr()
      vim.cmd("tabdo wincmd =")
      vim.cmd("tabnext " .. tab)
    end,
  })

  -- Restore last cursor position.
  autocmd("BufReadPost", {
    group = augroup,
    desc = "Restore the last cursor position",
    callback = function(ev)
      local ft = vim.bo[ev.buf].filetype
      if ft == "gitcommit" or ft == "gitrebase" then
        return
      end
      local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
      local count = vim.api.nvim_buf_line_count(ev.buf)
      if mark[1] > 0 and mark[1] <= count then
        pcall(vim.api.nvim_win_set_cursor, 0, mark)
      end
    end,
  })

  -- Close transient UI buffers cleanly with q.
  autocmd("FileType", {
    group = augroup,
    pattern = {
      "PlenaryTestPopup",
      "checkhealth",
      "dbout",
      "gitsigns-blame",
      "grug-far",
      "help",
      "lspinfo",
      "notify",
      "qf",
      "startuptime",
      "tsplayground",
    },
    desc = "Close transient buffers with q",
    callback = function(ev)
      vim.bo[ev.buf].buflisted = false
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) then
          vim.keymap.set("n", "q", function()
            vim.cmd("close")
            pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
          end, { buffer = ev.buf, silent = true, desc = "Quit buffer" })
        end
      end)
    end,
  })

  autocmd("FileType", {
    group = augroup,
    pattern = "man",
    desc = "Keep man buffers unlisted",
    callback = function(ev)
      vim.bo[ev.buf].buflisted = false
    end,
  })

  autocmd("FileType", {
    group = augroup,
    pattern = { "json", "jsonc", "json5" },
    desc = "Do not conceal JSON",
    callback = function()
      vim.opt_local.conceallevel = 0
    end,
  })

  autocmd("FileType", {
    group = augroup,
    pattern = { "text", "plaintex", "gitcommit" },
    desc = "Spell checking for plain prose buffers",
    callback = function()
      vim.opt_local.spell = true
      vim.opt_local.spelllang = { "en", "id" }
      vim.opt_local.wrap = true
    end,
  })

  autocmd("FileType", {
    group = augroup,
    desc = "Do not continue comments on o/O",
    callback = function()
      vim.bo.formatoptions = vim.bo.formatoptions:gsub("[cro]", "")
    end,
  })

  autocmd("TextYankPost", {
    group = augroup,
    desc = "Highlight the yanked region",
    callback = function()
      local hl = vim.hl or vim.highlight
      hl.on_yank({ timeout = 150 })
    end,
  })

  -- Start Treesitter per buffer and scope indentexpr only to buffers with a real parser.
  autocmd("FileType", {
    group = ts_group,
    desc = "Enable Treesitter highlighting and scoped indentexpr",
    callback = function(ev)
      if vim.bo[ev.buf].buftype ~= "" then
        return
      end
      local ok = pcall(vim.treesitter.start, ev.buf)
      if ok and pcall(require, "nvim-treesitter") then
        local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
        if lang and vim.treesitter.query.get(lang, "indents") then
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end
    end,
  })

  -- Enable inlay hints once per buffer (idempotent across toggles).
  autocmd("LspAttach", {
    group = lsp_group,
    desc = "Enable inlay hints once per buffer",
    callback = function(ev)
      local client = ev.data and vim.lsp.get_client_by_id(ev.data.client_id)
      if client and client:supports_method("textDocument/inlayHint") and vim.b[ev.buf].nvim_fn_inlay == nil then
        vim.b[ev.buf].nvim_fn_inlay = true
        vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
      end
    end,
  })
end

return M
