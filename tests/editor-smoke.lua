local failures = {}

local function check(label, ok, detail)
  if not ok then
    table.insert(failures, label .. (detail ~= nil and (": " .. tostring(detail)) or ""))
  end
end

-- The headline review command must work from a visual selection.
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

local cmds = vim.api.nvim_get_commands({})
for _, name in ipairs({ "YankRef", "YankRefText", "UserConfig", "Lazygit" }) do
  check(":" .. name .. " exists", cmds[name] ~= nil)
end
check(":Git is gone", cmds.Git == nil)

local plenary = vim.fn.globpath(vim.o.packpath, "pack/*/start/plenary*", false, true)
check("one plenary on the packpath", #plenary == 1, #plenary)

for _, f in ipairs(failures) do
  io.stderr:write("FAIL " .. f .. "\n")
end
io.stderr:write("editor smoke: " .. #failures .. " failure(s)\n")
if #failures > 0 then
  vim.cmd("cquit 1")
else
  vim.cmd("qall!")
end
