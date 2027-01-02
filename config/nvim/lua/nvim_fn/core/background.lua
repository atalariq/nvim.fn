-- Non-blocking desktop light/dark mode follower for Wana.
--
-- If the terminal already answered OSC 11 before init, 'background' is marked
-- `was_set` and Wana paints transparently right away. Otherwise (e.g. Rex, SSH,
-- headless), we start opaque so startup never blocks on D-Bus, and query the
-- xdg-desktop-portal asynchronously (plus on SIGUSR1) when not over SSH.
local M = {}

local modes = { ["1"] = "dark", ["2"] = "light" }
local query = {
  "busctl",
  "--user",
  "call",
  "org.freedesktop.portal.Desktop",
  "/org/freedesktop/portal/desktop",
  "org.freedesktop.portal.Settings",
  "ReadOne",
  "ss",
  "org.freedesktop.appearance",
  "color-scheme",
}

function M.setup()
  if vim.api.nvim_get_option_info2("background", {}).was_set then
    if vim.g.wana_transparent == nil then
      vim.g.wana_transparent = true
    end
    return
  end

  -- Unknown terminal background at startup: paint opaque immediately (0 ms wait).
  local user_forced_transparent = vim.g.wana_transparent
  if user_forced_transparent == nil then
    vim.g.wana_transparent = false
  end

  if vim.env.SSH_CONNECTION ~= nil or vim.fn.executable("busctl") ~= 1 then
    return
  end

  local followed
  local function follow(result)
    local mode = result.code == 0 and result.stdout and modes[result.stdout:match("u (%d)")]
    if not mode then
      return
    end
    -- Respect manual :set background=... overrides after initial sync.
    if followed ~= nil and vim.o.background ~= followed then
      return
    end
    followed = mode
    local needs_reload = false
    if user_forced_transparent == nil and vim.g.wana_transparent ~= true then
      vim.g.wana_transparent = true
      needs_reload = true
    end
    if vim.o.background ~= mode then
      vim.o.background = mode
      needs_reload = false -- OptionSet background already reloads colorscheme
    end
    if needs_reload and vim.g.colors_name == "wana" then
      vim.cmd.colorscheme("wana")
    end
  end

  local function probe(timeout)
    pcall(vim.system, query, { text = true, timeout = timeout or 500 }, vim.schedule_wrap(follow))
  end

  -- Defer initial D-Bus query so cold startup pays 0 ms.
  vim.schedule(function()
    probe(300)
  end)

  vim.api.nvim_create_autocmd("Signal", {
    group = vim.api.nvim_create_augroup("nvim_fn_background", { clear = true }),
    pattern = "SIGUSR1",
    desc = "Follow the desktop's light or dark mode",
    callback = function()
      for _, delay in ipairs({ 250, 1000, 3000 }) do
        vim.defer_fn(function()
          probe(1000)
        end, delay)
      end
    end,
  })
end

return M
