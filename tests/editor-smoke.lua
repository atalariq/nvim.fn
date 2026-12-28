-- Read this before anything below changes the option.
local background_pinned = vim.api.nvim_get_option_info2("background", {}).was_set

local failures = {}

local function check(label, ok, detail)
  if not ok then
    table.insert(failures, label .. (detail ~= nil and (": " .. tostring(detail)) or ""))
  end
end

check("wana colorscheme is active", vim.g.colors_name == "wana", vim.g.colors_name)
check("background is not pinned", not background_pinned)

-- Wana follows 'background', and only its Normal background can be see-through.
local background, transparent = vim.o.background, vim.g.wana_transparent
check("wana_transparent is set", type(transparent) == "boolean", transparent)
local function hl(name)
  return vim.api.nvim_get_hl(0, { name = name })
end
for _, mode in ipairs({ { name = "light", fg = 0x1f1915 }, { name = "dark", fg = 0xe5d4b5 } }) do
  vim.o.background = mode.name
  check(mode.name .. " Normal fg", hl("Normal").fg == mode.fg, hl("Normal").fg)
  vim.g.wana_transparent = true
  vim.cmd.colorscheme("wana")
  check(mode.name .. " transparent Normal has no bg", hl("Normal").bg == nil, hl("Normal").bg)
  check(mode.name .. " transparent NormalFloat keeps bg", hl("NormalFloat").bg ~= nil)
  vim.g.wana_transparent = false
  vim.cmd.colorscheme("wana")
  check(mode.name .. " opaque Normal has bg", hl("Normal").bg ~= nil)
end
vim.g.wana_transparent = transparent
vim.o.background = background
vim.cmd.colorscheme("wana")

local diag = vim.diagnostic.config()
check("diagnostics virtual_text is false", diag.virtual_text == false, diag.virtual_text)
check(
  "diagnostics virtual_lines uses current_line",
  type(diag.virtual_lines) == "table" and diag.virtual_lines.current_line == true,
  vim.inspect(diag.virtual_lines)
)

local common_cmds = vim.api.nvim_get_commands({})
check(":Cheatsheet exists", common_cmds.Cheatsheet ~= nil)
check(":Bdelete exists", common_cmds.Bdelete ~= nil)
check(":YankRef exists", common_cmds.YankRef ~= nil)
check(":YankRefText exists", common_cmds.YankRefText ~= nil)

-- The headline review command must work from a visual selection in both profiles.
local file = vim.fn.tempname() .. ".md"
vim.fn.writefile({ "one", "two", "three" }, file)
vim.cmd.edit(file)
vim.api.nvim_win_set_cursor(0, { 1, 0 })
local keys = vim.api.nvim_replace_termcodes("Vj<Space>yr", true, false, true)
vim.api.nvim_feedkeys(keys, "x", false)
local reg = vim.fn.getreg('"')
check("visual yank names the file", reg:find(vim.fn.fnamemodify(file, ":t"), 1, true) ~= nil, reg)
check("visual yank carries the range", reg:find(":1%-2") ~= nil, reg)
check("visual yank does not double the range", reg:find("'<,'>") == nil, reg)

-- A selected fence must not close the block early.
local fence_file = vim.fn.tempname() .. ".md"
vim.fn.writefile({ "```", "inside" }, fence_file)
vim.cmd.edit(fence_file)
vim.api.nvim_win_set_cursor(0, { 1, 0 })
vim.cmd("1,2YankRefText")
local fenced = vim.fn.getreg('"')
check("fence grows past backticks", fenced:find("````", 1, true) ~= nil, fenced)

-- Exercise the write hook in both profiles, with a normal write as a control.
local bytes = vim.fn.tempname()
vim.fn.writefile({ "bytes  " }, bytes, "b")
vim.cmd("silent edit ++bin " .. vim.fn.fnameescape(bytes))
check("opened in binary mode", vim.bo.binary)
vim.cmd("silent write")
check("binary write preserves bytes", vim.deep_equal(vim.fn.readfile(bytes, "b"), { "bytes  " }))
vim.bo.binary = false
vim.cmd("silent write")
check("code write trims spaces", vim.fn.readfile(bytes)[1] == "bytes")

if vim.env.NVIM_FN_PORTABLE then
  check("portable options", vim.o.shiftwidth == 2 and vim.o.number and vim.g.mapleader == " ")
  check("portable autocmds", #vim.api.nvim_get_autocmds({ group = "dotfiles" }) > 0)
  -- Search a nested file with both the current and alternate buffer named.
  local cwd = vim.fn.getcwd()
  local project = vim.fn.tempname()
  local marker = vim.fn.tempname()
  local queries = { "--help", "100% #1", "needle; touch " .. marker }
  vim.fn.mkdir(project .. "/sub", "p")
  vim.fn.writefile(queries, project .. "/sub/example.txt")
  vim.cmd.cd(project)
  local orig_input = vim.ui.input
  local fg_keys = vim.api.nvim_replace_termcodes("<Space>fg", true, false, true)
  for line, query in ipairs(queries) do
    vim.ui.input = function(_, cb)
      cb(query)
    end
    vim.fn.setqflist({})
    vim.api.nvim_feedkeys(fg_keys, "x", false)
    local hits = vim.fn.getqflist()
    local hit = hits[1]
    check(
      "portable grep finds " .. query,
      #hits == 1
        and hit.valid == 1
        and hit.lnum == line
        and vim.api.nvim_buf_get_name(hit.bufnr) == project .. "/sub/example.txt",
      #hits .. " quickfix entries"
    )
    vim.cmd.cclose()
  end
  vim.ui.input = orig_input
  vim.cmd.cd(cwd)
  check("portable grep escapes shell metacharacters", vim.uv.fs_stat(marker) == nil, marker)
  if vim.env.NVIM_FN_PORTABLE == "treesitter" then
    local configs = require("nvim-treesitter.configs")
    check("Treesitter setup", vim.tbl_contains(configs.get_ensure_installed_parsers(), "fish"))
    vim.bo.filetype = "fish"
    local parser = vim.treesitter.get_parser(0, "fish")
    check("fish parser loads", parser:parse()[1]:root():type() == "program")
  end
else
  local cmds = vim.api.nvim_get_commands({})
  for _, name in ipairs({ "YankRef", "YankRefText", "UserConfig", "Lazygit" }) do
    check(":" .. name .. " exists", cmds[name] ~= nil)
  end
  check(":Git is gone", cmds.Git == nil)

  local plenary = vim.fn.globpath(vim.o.packpath, "pack/*/start/plenary*", false, true)
  check("one plenary on the packpath", #plenary == 1, #plenary)

  -- fzf-lua brings X11 colours of its own. Wana has to replace the ones that are
  -- hard to read, so measure every picker colour on the page (WCAG AA is 4.5).
  local function luminance(color)
    local sum = 0
    for shift, weight in pairs({ [16] = 0.2126, [8] = 0.7152, [0] = 0.0722 }) do
      local c = bit.band(bit.rshift(color, shift), 255) / 255
      sum = sum + weight * (c <= 0.03928 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4)
    end
    return sum
  end
  for mode, page in pairs({ light = 0xf4f0e7, dark = 0x232c2f }) do
    vim.o.background = mode
    vim.cmd.colorscheme("wana")
    require("fzf-lua").setup_highlights()
    local seen = 0
    for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
      if name:match("^FzfLua") and def.fg then
        seen = seen + 1
        local a, b = luminance(def.fg), luminance(def.bg or page)
        local ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
        check(("%s %s is readable"):format(mode, name), ratio >= 4.5, ("%.2f"):format(ratio))
      end
    end
    check(mode .. " picker colours were measured", seen > 0)
  end
  vim.o.background = background
  vim.cmd.colorscheme("wana")
end

for _, f in ipairs(failures) do
  io.stderr:write("FAIL " .. f .. "\n")
end
io.stderr:write("editor smoke: " .. #failures .. " failure(s)\n")
if #failures > 0 then
  vim.cmd("cquit 1")
else
  vim.cmd("qall!")
end
