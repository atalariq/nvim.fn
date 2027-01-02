-- Global keymaps with clean leader namespaces and zero Normal/Visual collisions.
--
-- Leader groups:
--   <leader>f  Find / Search      <leader>g  Git & Diff (Lazygit/Diffbandit/Gitsigns)
--   <leader>h  Harpoon            <leader>c  Code / LSP / Format
--   <leader>x  Diagnostics / QF   <leader>u  UI & Behavior Toggles
--   <leader>m  Markdown / Typst   <leader>y  Yank references
--   <leader>b  Buffers            <leader>s  Sessions / Search & Replace
--   <leader>t  Terminal (Rex / native float)
local M = {}

function M.setup(cfg)
  local map = vim.keymap.set
  local buffers = require("nvim_fn.core.buffers")
  local zen = require("nvim_fn.core.zen")

  -- Insert mode.
  map("i", "jk", "<Esc>", { desc = "Normal mode" })
  map("i", "kj", "<Esc>", { desc = "Normal mode" })
  map("i", "<C-s>", "<Esc><cmd>update<cr>", { desc = "Save" })

  -- Movement and editing (Note: `<C-t>` stays untouched as native tag-stack pop).
  map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down" })
  map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up" })
  map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
  map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
  map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
  map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
  map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up, centered" })
  map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down, centered" })
  map("n", "n", "nzzzv", { desc = "Next search, centered" })
  map("n", "N", "Nzzzv", { desc = "Previous search, centered" })
  map("n", "Y", "y$", { desc = "Yank to end of line" })
  map("n", "J", "mzJ`z", { desc = "Join keeping cursor" })
  map("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next buffer" })
  map("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
  map("n", "<C-s>", "<cmd>update<cr>", { desc = "Save" })

  -- Visual-ONLY maps (pure "x" mode so Normal-mode `>>`, `<<`, etc. never break).
  map("x", "<", "<gv", { desc = "Indent left" })
  map("x", ">", ">gv", { desc = "Indent right" })

  -- Files, buffers, and references.
  map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
  map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
  map("n", "<leader>bn", "<cmd>enew<cr>", { desc = "New buffer" })
  map("n", "<leader>bv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
  map("n", "<leader>bd", function()
    buffers.delete()
  end, { desc = "Close buffer (keep split)" })
  map("n", "<A-q>", function()
    buffers.delete()
  end, { desc = "Close buffer" })
  map("n", "<A-Q>", function()
    buffers.delete(0, true)
  end, { desc = "Force close buffer" })
  map("n", "<leader>?", "<cmd>Cheatsheet<cr>", { desc = "Keymap cheatsheet" })
  map("n", "<leader>cd", function()
    local root = vim.fs.root(0, { ".git", "flake.nix", "package.json", "Cargo.toml", "go.mod", "pyproject.toml", "CMakeLists.txt" })
    vim.cmd.cd(root or vim.fn.expand("%:p:h"))
  end, { desc = "Cd to project root" })

  -- Review references for agent prompts.
  map("n", "<leader>yr", "<cmd>YankRef<cr>", { desc = "Yank path:line" })
  map("n", "<leader>yR", "<cmd>YankRefText<cr>", { desc = "Yank path:line and text" })
  map("x", "<leader>yr", ":YankRef<cr>", { desc = "Yank path:range" })
  map("x", "<leader>yR", ":YankRefText<cr>", { desc = "Yank path:range and text" })

  -- UI & behavior toggles (<leader>u).
  map("n", "<leader>uw", function()
    vim.wo.wrap = not vim.wo.wrap
  end, { desc = "Toggle wrap" })
  map("n", "<leader>ul", function()
    local lines = vim.diagnostic.config().virtual_lines
    if lines then
      vim.diagnostic.config({ virtual_lines = false, virtual_text = true })
    else
      vim.diagnostic.config({ virtual_lines = { current_line = true }, virtual_text = false })
    end
  end, { desc = "Toggle diagnostic virtual lines" })
  map("n", "<leader>uz", zen.toggle, { desc = "Toggle Zen writing mode" })
  map("n", "<leader>ud", function()
    pcall(vim.cmd.packadd, "nvim.undotree")
    if vim.fn.exists(":Undotree") == 2 then
      vim.cmd.Undotree()
    else
      vim.notify("Built-in nvim.undotree unavailable (requires Neovim 0.12+)", vim.log.levels.WARN)
    end
  end, { desc = "Toggle built-in Undotree" })

  -- Git & Diff TUI launchers (<leader>g).
  map("n", "<leader>gg", "<cmd>Lazygit<cr>", { desc = "Lazygit (repo root)" })
  map("n", "<leader>gd", "<cmd>Diffbandit<cr>", { desc = "Diffbandit (repo root)" })
  map("n", "<leader>gD", function()
    pcall(vim.cmd.packadd, "nvim.difftool")
    vim.notify("Loaded nvim.difftool (:DiffTool <left> <right>)")
  end, { desc = "Load built-in DiffTool" })

  -- Terminal (<leader>t) via Rex-first / native float runner.
  map("n", "<leader>tt", "<cmd>TermHorizontal<cr>", { desc = "Terminal (horizontal / Rex)" })
  map("n", "<leader>tv", "<cmd>TermVertical<cr>", { desc = "Terminal (vertical / Rex)" })
  map("n", "<leader>tf", "<cmd>TermFloat<cr>", { desc = "Terminal (float)" })

  -- Sessions (<leader>s).
  map("n", "<leader>ss", function()
    local file = vim.fn.stdpath("state") .. "/session.vim"
    vim.cmd("mksession! " .. vim.fn.fnameescape(file))
    vim.notify("Session saved to " .. file)
  end, { desc = "Save session" })
  map("n", "<leader>sl", function()
    local file = vim.fn.stdpath("state") .. "/session.vim"
    if vim.fn.filereadable(file) == 1 then
      vim.cmd("source " .. vim.fn.fnameescape(file))
      vim.notify("Session loaded")
    else
      vim.notify("No saved session yet", vim.log.levels.WARN)
    end
  end, { desc = "Load session" })

  -- Quickfix navigation.
  map("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix item" })
  map("n", "[q", "<cmd>cprevious<cr>", { desc = "Previous quickfix item" })

  -- Full vs portable-minimal pickers, explorer, and formatters.
  if cfg.full then
    local fzf = function(cmd)
      return "<cmd>FzfLua " .. cmd .. "<cr>"
    end
    map("n", "<leader><leader>", fzf("buffers"), { desc = "Buffers" })
    map("n", "<leader>ff", fzf("files"), { desc = "Find files" })
    map("n", "<leader>fg", fzf("live_grep"), { desc = "Live grep" })
    map("n", "<leader>fw", fzf("grep_cword"), { desc = "Grep word under cursor" })
    map("n", "<leader>fb", fzf("buffers"), { desc = "Buffers" })
    map("n", "<leader>fh", fzf("help_tags"), { desc = "Help tags" })
    map("n", "<leader>fk", fzf("keymaps"), { desc = "Keymaps" })
    map("n", "<leader>fo", fzf("oldfiles"), { desc = "Old files" })
    map("n", "<leader>fr", fzf("resume"), { desc = "Resume search" })
    map("n", "<leader>fp", fzf("builtin"), { desc = "All pickers" })
    map("n", "<leader>fs", fzf("lsp_document_symbols"), { desc = "Document symbols" })
    map("n", "<leader>fS", fzf("lsp_workspace_symbols"), { desc = "Workspace symbols" })
    map("n", "<leader>fd", fzf("diagnostics_document"), { desc = "Document diagnostics" })
    map("n", "<leader>fD", fzf("diagnostics_workspace"), { desc = "Workspace diagnostics" })
    map("n", "<leader>fq", fzf("quickfix"), { desc = "Quickfix" })

    map("n", "<leader>e", "<cmd>Oil<cr>", { desc = "File explorer (Oil)" })
    map("n", "<leader>E", function()
      vim.cmd.cd(vim.fn.expand("%:p:h"))
      vim.cmd.Oil()
    end, { desc = "File explorer here" })

    map("n", "<leader>sr", "<cmd>GrugFar<cr>", { desc = "Search and replace" })
    map("n", "<leader>p", "<cmd>PasteImage<cr>", { desc = "Paste image" })

    map("n", "<leader>cf", function()
      require("conform").format({ async = true, lsp_format = "fallback" })
    end, { desc = "Format buffer" })

    map("n", "<leader>uf", "<cmd>FormatToggle<cr>", { desc = "Toggle format-on-save (global)" })
    map("n", "<leader>uF", "<cmd>FormatToggle!<cr>", { desc = "Toggle format-on-save (buffer)" })
    map("n", "<leader>uc", function()
      vim.g.nvim_fn_cmp_auto = not vim.g.nvim_fn_cmp_auto
      vim.notify("auto-completion " .. (vim.g.nvim_fn_cmp_auto and "enabled" or "manual (<C-Space>)"))
    end, { desc = "Toggle auto-completion popup" })

    -- Gitsigns extra maps under <leader>g (hunk jump ]h/[h defined in gitsigns spec).
    map("n", "<leader>gp", "<cmd>Gitsigns preview_hunk_inline<cr>", { desc = "Preview hunk inline" })
    map("n", "<leader>gb", "<cmd>Gitsigns blame<cr>", { desc = "Blame buffer" })
    map("n", "<leader>gl", "<cmd>Gitsigns blame_line<cr>", { desc = "Blame line" })
    map("n", "<leader>gs", "<cmd>Gitsigns stage_hunk<cr>", { desc = "Stage hunk" })
    map("n", "<leader>gr", "<cmd>Gitsigns reset_hunk<cr>", { desc = "Reset hunk" })
    map("x", "<leader>gs", ":Gitsigns stage_hunk<cr>", { desc = "Stage hunk" })
    map("x", "<leader>gr", ":Gitsigns reset_hunk<cr>", { desc = "Reset hunk" })
    map("n", "<leader>gS", "<cmd>Gitsigns stage_buffer<cr>", { desc = "Stage buffer" })
    map("n", "<leader>gu", "<cmd>Gitsigns undo_stage_hunk<cr>", { desc = "Undo stage hunk" })
  else
    -- Portable minimal search & navigation using built-ins only.
    map("n", "<leader>ff", function()
      vim.ui.input({ prompt = "find: " }, function(input)
        if input and input ~= "" then
          vim.cmd("find " .. vim.fn.fnameescape(input))
        end
      end)
    end, { desc = "Find file" })
    map("n", "<leader>fg", function()
      vim.ui.input({ prompt = "grep: " }, function(input)
        if input and input ~= "" then
          vim.cmd("silent grep! -- " .. vim.fn.shellescape(input, 1) .. " .")
          vim.cmd.copen()
        end
      end)
    end, { desc = "Grep and open quickfix" })
    map("n", "<leader>fb", "<cmd>buffers<cr>", { desc = "Buffers" })
    map("n", "<leader>fh", "<cmd>help<cr>", { desc = "Help" })
    map("n", "<leader>fk", "<cmd>map<cr>", { desc = "Keymaps" })
    map("n", "<leader>fo", "<cmd>oldfiles<cr>", { desc = "Old files" })
    map("n", "<leader>fq", "<cmd>copen<cr>", { desc = "Quickfix" })
    map("n", "<leader>fd", function()
      vim.diagnostic.setloclist()
    end, { desc = "Document diagnostics" })
    map("n", "<leader>fD", function()
      vim.diagnostic.setqflist()
    end, { desc = "Workspace diagnostics" })
    map("n", "<leader>e", "<cmd>edit .<cr>", { desc = "File explorer" })
    map("n", "<leader>cf", function()
      vim.lsp.buf.format({ async = true })
    end, { desc = "Format buffer (LSP)" })
  end
end

return M
