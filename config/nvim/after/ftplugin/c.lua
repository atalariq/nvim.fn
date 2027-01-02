vim.keymap.set("n", "<leader>ch", function()
  require("nvim_fn.packs.cpp").switch_source_header()
end, { buffer = true, silent = true, desc = "C: switch source/header" })
