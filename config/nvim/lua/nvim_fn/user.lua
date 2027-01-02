-- Personal override layer for nvim.fn.
--
-- Primary path: $NVIM_FN_USER/user.lua or ~/.config/nvim-fn/user.lua.
-- Migration fallback: if the primary file does not exist and $NVIM_FN_USER is
-- unset, reads legacy ~/.config/nvf/user.lua so existing hosts keep working.
local M = {}

local function resolve_paths()
  local explicit = vim.env.NVIM_FN_USER
  local dir = (explicit and explicit ~= "") and explicit or vim.fn.stdpath("config")
  local primary = dir .. "/user.lua"
  if vim.fn.filereadable(primary) == 1 then
    return dir, primary
  end
  if not explicit or explicit == "" then
    local xdg = vim.env.XDG_CONFIG_HOME
    local config_base = (xdg and xdg ~= "") and xdg or (vim.fn.expand("~") .. "/.config")
    local legacy_dir = config_base .. "/nvf"
    local legacy_file = legacy_dir .. "/user.lua"
    if vim.fn.filereadable(legacy_file) == 1 then
      return legacy_dir, legacy_file
    end
  end
  return dir, primary
end

local function ensure_lua_path(dir)
  M._paths = M._paths or {}
  if not M._paths[dir] then
    package.path = ("%s/lua/?.lua;%s/lua/?/init.lua;"):format(dir, dir) .. package.path
    M._paths[dir] = true
  end
end

function M.load()
  local dir, file = resolve_paths()
  M.dir = dir
  M.file = file
  vim.g.nvim_fn_user = dir

  if vim.fn.isdirectory(dir) == 0 or vim.fn.filereadable(file) == 0 then
    return false
  end
  ensure_lua_path(dir)
  local ok, err = pcall(dofile, file)
  if not ok then
    vim.notify(("user layer (%s): %s"):format(file, err), vim.log.levels.ERROR)
    return false
  end
  return true
end

function M.edit()
  local explicit = vim.env.NVIM_FN_USER
  local dir = (explicit and explicit ~= "") and explicit or vim.fn.stdpath("config")
  local file = dir .. "/user.lua"
  vim.fn.mkdir(dir, "p")
  if vim.fn.filereadable(file) == 0 then
    vim.fn.writefile({
      "-- Personal override layer for nvim.fn.",
      "-- Loaded after the packaged config; edits here need no rebuild.",
      "-- :UserConfigReload re-runs this file in the current session.",
      "",
      '-- vim.opt.relativenumber = false',
      '-- vim.keymap.set("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })',
    }, file)
  end
  vim.cmd.edit(vim.fn.fnameescape(file))
end

function M.setup()
  vim.api.nvim_create_user_command("UserConfig", M.edit, { desc = "Open the personal user.lua layer" })
  vim.api.nvim_create_user_command("UserConfigReload", function()
    M.load()
    vim.notify("user layer reloaded")
  end, { desc = "Reload the personal user.lua layer" })
  M.load()
end

return M
