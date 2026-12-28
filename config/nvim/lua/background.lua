-- Follow the desktop's light or dark mode.
--
-- Nvim asks the terminal for its background colour before this file runs, and
-- follows later changes by itself (:h 'background'). Some terminals never
-- answer (Rex), so for those ask the desktop portal: once now, and again on
-- SIGUSR1, which the desktop sends when the mode changes.
--
-- The packaged profile pastes this file into its init, so no top-level return.
if not vim.api.nvim_get_option_info2("background", {}).was_set then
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

  local followed
  local function follow(result)
    local mode = result.code == 0 and modes[result.stdout:match("u (%d)")]
    -- A different value means someone ran :set background. Leave it alone.
    if mode and (followed == nil or vim.o.background == followed) then
      followed = mode
      if vim.o.background ~= mode then
        vim.o.background = mode
      end
    end
  end

  -- Over SSH the portal on this side describes another screen.
  if vim.env.SSH_CONNECTION == nil and vim.fn.executable("busctl") == 1 then
    follow(vim.system(query, { text = true, timeout = 200 }):wait())
    vim.api.nvim_create_autocmd("Signal", {
      pattern = "SIGUSR1",
      desc = "Follow the desktop's light or dark mode",
      callback = function()
        -- Noctalia signals before the portal knows the new mode, so keep asking.
        for _, delay in ipairs({ 250, 1000, 3000 }) do
          vim.defer_fn(function()
            vim.system(query, { text = true, timeout = 1000 }, vim.schedule_wrap(follow))
          end, delay)
        end
      end,
    })
  end

  -- Nobody knows the mode, so paint our own background to stay readable.
  if not followed then
    vim.g.wana_transparent = false
  end
end
