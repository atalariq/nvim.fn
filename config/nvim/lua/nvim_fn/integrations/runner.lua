-- External TUI & terminal runner: Rex-first with native Neovim floating fallback.
-- Replaces toggleterm.nvim cleanly without claiming <C-t>.
local M = {}

local function repo_root()
  local name = vim.api.nvim_buf_get_name(0)
  local dir = name ~= "" and vim.fn.fnamemodify(name, ":p:h") or vim.fn.getcwd()
  local out = vim.fn.systemlist({ "git", "-C", dir, "rev-parse", "--show-toplevel" })
  if vim.v.shell_error == 0 and out[1] and out[1] ~= "" then
    return out[1]
  end
  return dir
end

local function in_rex(cfg)
  return cfg.integrations
    and cfg.integrations.rex ~= false
    and (vim.env.TERM_PROGRAM == "rex" or (vim.env.REX_BLOCK ~= nil and vim.env.REX_BLOCK ~= ""))
    and vim.fn.executable("rex") == 1
end

local function open_float(cmd, opts)
  opts = opts or {}
  local width = math.floor(vim.o.columns * (opts.width or 0.88))
  local height = math.floor(vim.o.lines * (opts.height or 0.86))
  local row = math.max(math.floor((vim.o.lines - height) / 2) - 1, 0)
  local col = math.max(math.floor((vim.o.columns - width) / 2), 0)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = opts.title and (" " .. opts.title .. " ") or nil,
    title_pos = opts.title and "center" or nil,
  })

  local job_opts = {
    cwd = opts.cwd or vim.fn.getcwd(),
    on_exit = function()
      vim.schedule(function()
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          pcall(vim.api.nvim_buf_delete, buf, { force = true })
        end
        vim.cmd("checktime")
      end)
    end,
  }
  vim.fn.jobstart(cmd or { vim.o.shell }, vim.tbl_extend("force", job_opts, { term = true }))
  vim.cmd.startinsert()
end

local function open_split(direction, cwd)
  if direction == "vertical" then
    vim.cmd("vsplit")
  else
    vim.cmd("botright 15split")
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(0, buf)
  vim.bo[buf].bufhidden = "wipe"
  vim.fn.jobstart({ vim.o.shell }, { cwd = cwd or vim.fn.getcwd(), term = true })
  vim.cmd.startinsert()
end

function M.launch_tui(cfg, bin, args, label)
  if vim.fn.executable(bin) ~= 1 then
    vim.notify(bin .. " is not on PATH", vim.log.levels.WARN)
    return
  end
  local cwd = repo_root()
  local argv = vim.list_extend({ bin }, args or {})
  if in_rex(cfg) then
    local rex_cmd = { "rex", "run", "-c", cwd, "--label", label or bin, "--" }
    vim.list_extend(rex_cmd, argv)
    vim.system(rex_cmd, { text = true }, vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        open_float(argv, { cwd = cwd, title = label or bin })
      end
    end))
    return
  end
  open_float(argv, { cwd = cwd, title = label or bin })
end

function M.open_term(cfg, mode)
  local cwd = vim.fn.getcwd()
  if mode == "float" then
    open_float(nil, { cwd = cwd, title = "Terminal" })
    return
  end
  if in_rex(cfg) then
    local split = mode == "vertical" and "right" or "below"
    local ratio = mode == "vertical" and "40" or "30"
    vim.system(
      { "rex", "split", "--split=" .. split, "--ratio", ratio, "-c", cwd },
      { text = true },
      vim.schedule_wrap(function(res)
        if res.code ~= 0 then
          open_split(mode, cwd)
        end
      end)
    )
    return
  end
  open_split(mode, cwd)
end

function M.setup(cfg)
  vim.api.nvim_create_user_command("Lazygit", function()
    M.launch_tui(cfg, "lazygit", {}, "lazygit")
  end, { desc = "Open lazygit at the repository root" })

  vim.api.nvim_create_user_command("Diffbandit", function()
    M.launch_tui(cfg, "diffbandit", {}, "diffbandit")
  end, { desc = "Open diffbandit at the repository root" })

  vim.api.nvim_create_user_command("TermHorizontal", function()
    M.open_term(cfg, "horizontal")
  end, { desc = "Open horizontal terminal (Rex split or native)" })

  vim.api.nvim_create_user_command("TermVertical", function()
    M.open_term(cfg, "vertical")
  end, { desc = "Open vertical terminal (Rex split or native)" })

  vim.api.nvim_create_user_command("TermFloat", function()
    M.open_term(cfg, "float")
  end, { desc = "Open floating terminal" })
end

return M
