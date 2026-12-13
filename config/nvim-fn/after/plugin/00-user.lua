-- Personal layer for the packaged editor.
--
-- The editor itself is a read-only store path: options, maps and plugins are
-- built by Nix. This file runs after all of that, from a path the user owns, so
-- a change here needs no rebuild.
--
-- Location: $NVIM_FN_USER, or stdpath("config") which is ~/.config/nvf because
-- the wrapper sets NVIM_APPNAME=nvf. `:UserConfig` opens it and writes a
-- starter file on first use; `:UserConfigReload` re-runs it.

local M = {
  dir = vim.env.NVIM_FN_USER or vim.fn.stdpath("config"),
}
M.file = M.dir .. "/user.lua"

function M.load()
  if vim.fn.isdirectory(M.dir) == 0 or vim.fn.filereadable(M.file) == 0 then
    return
  end
  -- A `require` inside the layer resolves against <dir>/lua.
  if not M.on_path then
    package.path = ("%s/lua/?.lua;%s/lua/?/init.lua;"):format(M.dir, M.dir) .. package.path
    M.on_path = true
  end
  local ok, err = pcall(dofile, M.file)
  if not ok then
    vim.notify(("user layer: %s"):format(err), vim.log.levels.ERROR)
  end
end

function M.edit()
  vim.fn.mkdir(M.dir, "p")
  if vim.fn.filereadable(M.file) == 0 then
    vim.fn.writefile({
      "-- Personal layer for the packaged editor.",
      "-- Loaded after the Nix config; nothing here needs a rebuild.",
      "-- :UserConfigReload re-runs this file after an edit.",
      "",
      "-- vim.opt.relativenumber = false",
      "-- vim.keymap.set(\"n\", \"<leader>q\", \"<cmd>quit<cr>\", { desc = \"Quit\" })",
      "-- vim.pack.add({ { src = \"https://github.com/owner/plugin\" } })",
    }, M.file)
  end
  vim.cmd.edit(vim.fn.fnameescape(M.file))
end

vim.g.nvim_fn_user = M.dir

vim.api.nvim_create_user_command("UserConfig", M.edit, { desc = "Open the personal layer" })
vim.api.nvim_create_user_command("UserConfigReload", function()
  M.load()
  vim.notify("user layer reloaded")
end, { desc = "Reload the personal layer" })

M.load()
