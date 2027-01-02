-- Lightweight pure-Lua async Wakatime / Wakapi heartbeat integration.
--
-- Requires no external plugin and never downloads binaries. Activates only
-- when `wakatime-cli` is on PATH and `~/.wakatime.cfg` exists (which holds
-- either a WakaTime or self-hosted Wakapi endpoint and API key).
local M = {}

local HEARTBEAT_INTERVAL_SEC = 120
local last_file = nil
local last_sent = 0

local function wakatime_config_exists()
  local cfg_path = vim.env.WAKATIME_HOME and (vim.env.WAKATIME_HOME .. "/.wakatime.cfg")
    or (vim.fn.expand("~") .. "/.wakatime.cfg")
  return vim.uv.fs_stat(cfg_path) ~= nil
end

local function send_heartbeat(bufnr, is_write)
  if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].buftype ~= "" then
    return
  end
  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" or vim.uv.fs_stat(file) == nil then
    return
  end

  local now = os.time()
  if not is_write and file == last_file and (now - last_sent) < HEARTBEAT_INTERVAL_SEC then
    return
  end

  last_file = file
  last_sent = now

  local pos = vim.api.nvim_win_get_cursor(0)
  local lines = vim.api.nvim_buf_line_count(bufnr)
  local cmd = {
    "wakatime-cli",
    "--entity",
    file,
    "--plugin",
    "neovim-nvim-fn/1.0",
    "--lineno",
    tostring(pos[1]),
    "--cursorpos",
    tostring(pos[2] + 1),
    "--lines-in-file",
    tostring(lines),
  }
  if is_write then
    cmd[#cmd + 1] = "--write"
  end

  pcall(vim.system, cmd, { detach = true })
end

function M.setup()
  if vim.fn.executable("wakatime-cli") ~= 1 or not wakatime_config_exists() then
    return
  end

  local group = vim.api.nvim_create_augroup("nvim_fn_wakatime", { clear = true })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    callback = function(ev)
      send_heartbeat(ev.buf, true)
    end,
  })
  vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave" }, {
    group = group,
    callback = function(ev)
      send_heartbeat(ev.buf, false)
    end,
  })
end

return M
